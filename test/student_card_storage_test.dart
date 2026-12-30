import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hue_campus_trade/core/services/student_card_storage.dart';

void main() {
  const student = '11111111-1111-4111-8111-111111111111';
  const anotherStudent = '22222222-2222-4222-8222-222222222222';
  const filename = 'card_1750000000000000_0123456789abcdef.jpg';

  test('accepts only a private card path belonging to the expected owner', () {
    expect(
      StudentCardStorage.isCardPath('$student/$filename', ownerId: student),
      isTrue,
    );
    expect(
      StudentCardStorage.isCardPath('$student/$filename', ownerId: anotherStudent),
      isFalse,
    );
    for (final path in [
      null,
      'https://example.invalid/storage/v1/object/public/product-images/p.jpg',
      '$student/../$filename',
      '$student/$filename?token=private',
      '$student/$filename\n',
    ]) {
      expect(StudentCardStorage.isCardPath(path, ownerId: student), isFalse);
    }
  });

  test('identifies whitelisted formats from bytes, not a submitted name', () {
    StudentCardImageType? type(List<int> bytes) =>
        StudentCardStorage.imageType(Uint8List.fromList(bytes));
    expect(type([0xff, 0xd8, 0xff]), StudentCardImageType.jpeg);
    expect(
      type([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
      StudentCardImageType.png,
    );
    expect(
      type([0x52, 0x49, 0x46, 0x46, 0, 0, 0, 0, 0x57, 0x45, 0x42, 0x50]),
      StudentCardImageType.webp,
    );
    expect(type([0x52, 0x49, 0x46, 0x46]), isNull);
    expect(type([0x47, 0x49, 0x46]), isNull);
  });
}
