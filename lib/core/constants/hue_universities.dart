class HueUniversity {
  final int id;
  final String name;
  final String code;
  final String emailDomain;

  const HueUniversity({
    required this.id,
    required this.name,
    required this.code,
    required this.emailDomain,
  });

  static const List<HueUniversity> list = [
    HueUniversity(
      id: 1,
      name: 'Trường Đại học Khoa học',
      code: 'HUSC',
      emailDomain: 'husc.edu.vn',
    ),
    HueUniversity(
      id: 2,
      name: 'Trường Đại học Kinh tế',
      code: 'HCE',
      emailDomain: 'hce.edu.vn',
    ),
    HueUniversity(
      id: 3,
      name: 'Trường Đại học Ngoại ngữ',
      code: 'HUFLIS',
      emailDomain: 'huflis.edu.vn',
    ),
    HueUniversity(
      id: 4,
      name: 'Trường Đại học Nông Lâm',
      code: 'HUAF',
      emailDomain: 'huaf.edu.vn',
    ),
    HueUniversity(
      id: 5,
      name: 'Trường Đại học Sư phạm',
      code: 'DHSP',
      emailDomain: 'dhsphue.edu.vn',
    ),
    HueUniversity(
      id: 6,
      name: 'Trường Đại học Luật',
      code: 'HUL',
      emailDomain: 'hul.edu.vn',
    ),
    HueUniversity(
      id: 7,
      name: 'Trường Đại học Y - Dược',
      code: 'HueUMP',
      emailDomain: 'huemed-univ.edu.vn',
    ),
    HueUniversity(
      id: 8,
      name: 'Trường Du lịch',
      code: 'HUHT',
      emailDomain: 'huht.edu.vn',
    ),
    HueUniversity(
      id: 9,
      name: 'Trường Đại học Nghệ thuật',
      code: 'HUA',
      emailDomain: 'hueuni.edu.vn',
    ),
    HueUniversity(
      id: 10,
      name: 'Khoa Kỹ thuật và Công nghệ',
      code: 'HSET',
      emailDomain: 'hueuni.edu.vn',
    ),
    HueUniversity(
      id: 11,
      name: 'Khoa Quốc tế',
      code: 'HUEIS',
      emailDomain: 'hueuni.edu.vn',
    ),
    HueUniversity(
      id: 12,
      name: 'Khoa Giáo dục Thể chất',
      code: 'HUE-FPE',
      emailDomain: 'hueuni.edu.vn',
    ),
    HueUniversity(
      id: 13,
      name: 'Phân hiệu ĐH Huế tại Quảng Trị',
      code: 'HUE-QT',
      emailDomain: 'hueuni.edu.vn',
    ),
  ];

  static const List<String> validEmailDomains = [
    'husc.edu.vn',
    'hce.edu.vn',
    'huflis.edu.vn',
    'huaf.edu.vn',
    'dhsphue.edu.vn',
    'hul.edu.vn',
    'huemed-univ.edu.vn',
    'huht.edu.vn',
    'hueuni.edu.vn',
  ];

  static bool isValidHueEmail(String email) {
    final lower = email.trim().toLowerCase();
    for (final domain in validEmailDomains) {
      if (lower.endsWith('@$domain')) return true;
    }
    return false;
  }
}
