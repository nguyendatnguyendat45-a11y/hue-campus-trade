param([string]$PostgresBin = 'C:\Program Files\PostgreSQL\16\bin')
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$repo = Split-Path -Parent $PSScriptRoot
$pg = (Resolve-Path -LiteralPath $PostgresBin).Path
$init = Join-Path $pg 'initdb.exe'
$ctl = Join-Path $pg 'pg_ctl.exe'
$psql = Join-Path $pg 'psql.exe'
$temp = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
$dir = Join-Path $temp ('campustrade-db-check-' + [guid]::NewGuid().ToString('N'))
$data = Join-Path $dir 'pgdata'
$pwFile = Join-Path $dir 'pgpass-init.txt'
$pidFile = Join-Path $data 'postmaster.pid'
$log = Join-Path $dir 'postgres.log'
$port = Get-Random -Minimum 43100 -Maximum 49100
$oldPw = $env:PGPASSWORD
$oldEncoding = $env:PGCLIENTENCODING
$oldTimeout = $env:PGCONNECT_TIMEOUT
$secret = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
$utf8 = [Text.UTF8Encoding]::new($false)
$argsForPg = @('-X', '-q', '-w', '-v', 'ON_ERROR_STOP=1', '-h', '127.0.0.1',
    '-p', "$port", '-U', 'campus_checker', '-d', 'postgres')
function Invoke-Check([string]$relativePath, [string]$label) {
    $file = Join-Path $repo $relativePath
    $result = & $psql @argsForPg -f $file 2>&1
    if ($LASTEXITCODE -ne 0) {
        $result | Select-Object -Last 15 | Write-Output
        throw "Failed: $label"
    }
    "PASS: $label"
}
function Start-HiddenCtl($arguments, $prefix) {
    $opts = @{
       FilePath = $ctl
       ArgumentList = $arguments
       WindowStyle = 'Hidden'
       RedirectStandardOutput = (Join-Path $dir ($prefix + '-out.log'))
       RedirectStandardError = (Join-Path $dir ($prefix + '-err.log'))
       PassThru = $true
    }
    Start-Process @opts
}

New-Item -ItemType Directory -Path $dir | Out-Null
$launch = $null
try {
    $env:PGPASSWORD = $secret
    $env:PGCLIENTENCODING = 'UTF8'
    $env:PGCONNECT_TIMEOUT = '3'
    [IO.File]::WriteAllText($pwFile, $secret + [char]10, $utf8)
    & $init -D $data -U campus_checker -A scram-sha-256 "--pwfile=$pwFile" --no-locale -E UTF8 | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not initialize disposable PostgreSQL' }
    Remove-Item -LiteralPath $pwFile -Force
    $launch = Start-HiddenCtl @('start', '-D', ('"' + $data + '"'), '-l', ('"' + $log + '"'),
        '-o', ('"-h 127.0.0.1 -p ' + $port + ' -c wal_level=logical"'), '-w') 'start'
    $ready = $false
    for ($i = 0; $i -lt 150; $i++) {
        if (Test-Path -LiteralPath $pidFile) {
            $lines = @(Get-Content -LiteralPath $pidFile)
            if ($lines.Count -ge 8 -and $lines[3] -eq [string]$port -and $lines[7].Trim() -eq 'ready') {
                $ready = $true
                break
            }
        }
        if ($launch.HasExited -and $launch.ExitCode -ne 0) { break }
        Start-Sleep -Milliseconds 200
    }
    if (!$ready) {
        Get-Content -LiteralPath (Join-Path $dir 'start-err.log') -ErrorAction SilentlyContinue
        throw 'Disposable PostgreSQL did not become ready'
    }
    $actual = & $psql @argsForPg -At -c 'SHOW data_directory'
    if ($LASTEXITCODE -ne 0 -or [IO.Path]::GetFullPath($actual) -ne [IO.Path]::GetFullPath($data)) {
        throw 'Local connection does not match the disposable PostgreSQL directory'
    }
    Invoke-Check 'scripts/test_db_fixture.sql' 'minimal Supabase-compatible fixture'
    Invoke-Check 'docs/database_schema.sql' 'schema first run + automatic checks'
    Invoke-Check 'scripts/test_db_behavior.sql' 'synthetic profile, private card, rating and chat behavior'
    Invoke-Check 'docs/seed_data.sql' 'optional seed first run'
    Invoke-Check 'docs/seed_data.sql' 'optional seed rerun'
    Invoke-Check 'docs/database_schema.sql' 'schema rerun with demo data + automatic checks'
} finally {
    $env:PGPASSWORD = $oldPw
    $env:PGCLIENTENCODING = $oldEncoding
    $env:PGCONNECT_TIMEOUT = $oldTimeout
    $cleanup = ($null -eq $launch -or ($launch.HasExited -and !(Test-Path -LiteralPath $pidFile)))
    if (Test-Path -LiteralPath $pidFile) {
        $stop = Start-HiddenCtl @('stop', '-D', ('"' + $data + '"'), '-m', 'fast', '-w') 'stop'
        $cleanup = $stop.WaitForExit(25000) -and $stop.ExitCode -eq 0 -and !(Test-Path -LiteralPath $pidFile)
    }
    $full = [IO.Path]::GetFullPath($dir)
    if ($cleanup -and ([IO.Path]::GetDirectoryName($full).TrimEnd([char]92) -eq $temp.TrimEnd([char]92)) -and
       ([IO.Path]::GetFileName($full) -match '^campustrade-db-check-[a-f0-9]{32}$')) {
        Remove-Item -LiteralPath $full -Recurse -Force
    } elseif (!$cleanup) {
        Write-Warning 'Shutdown could not be verified; disposable files were kept.'
    }
}
