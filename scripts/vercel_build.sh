#!/usr/bin/env bash
set -euo pipefail

echo "==> Preparing Flutter SDK..."
FLUTTER_DIR="${HOME}/flutter"
if [ ! -d "${FLUTTER_DIR}" ]; then
  git clone https://github.com/flutter/flutter.git --depth 1 -b stable "${FLUTTER_DIR}"
fi

export PATH="${FLUTTER_DIR}/bin:${PATH}"

flutter --version
flutter config --enable-web --no-analytics

# Tạo file .env từ biến môi trường được cấu hình trong Vercel Dashboard
echo "==> Generating .env from environment variables..."
: > .env

if [ -n "${SUPABASE_URL:-}" ]; then
  echo "SUPABASE_URL=${SUPABASE_URL}" >> .env
fi

if [ -n "${SUPABASE_PUBLISHABLE_KEY:-}" ]; then
  echo "SUPABASE_PUBLISHABLE_KEY=${SUPABASE_PUBLISHABLE_KEY}" >> .env
  echo "SUPABASE_ANON_KEY=${SUPABASE_PUBLISHABLE_KEY}" >> .env
elif [ -n "${SUPABASE_ANON_KEY:-}" ]; then
  echo "SUPABASE_PUBLISHABLE_KEY=${SUPABASE_ANON_KEY}" >> .env
  echo "SUPABASE_ANON_KEY=${SUPABASE_ANON_KEY}" >> .env
fi

if [ ! -s ".env" ]; then
  echo "==> CẢNH BÁO: Chưa tìm thấy biến SUPABASE_URL hoặc SUPABASE_PUBLISHABLE_KEY trong Vercel Environment Variables!"
  echo "==> Vui lòng vào Vercel Dashboard > Settings > Environment Variables để cấu hình cho dự án."
fi

echo "==> Installing dependencies..."
flutter pub get

echo "==> Building Flutter Web (release)..."
flutter build web --release
