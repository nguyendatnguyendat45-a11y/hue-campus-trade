import 'package:flutter_test/flutter_test.dart';
import 'package:hue_campus_trade/core/utils/formatters.dart';
import 'package:hue_campus_trade/features/product/controllers/product_controller.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _UnusableClient extends Fake implements SupabaseClient {}

void main() {
  test('parses valid Vietnamese listing prices and currency suffixes', () {
    expect(Formatters.parseVndPrice('50000'), 50000);
    expect(Formatters.parseVndPrice(' 50.000 đ '), 50000);
    expect(Formatters.parseVndPrice('50,000₫'), 50000);
    expect(Formatters.parseVndPrice('50 000 VND'), 50000);
    expect(Formatters.parseVndPrice('1.234,50 đ'), 1234.50);
    expect(Formatters.parseVndPrice('0'), 0);
    expect(Formatters.parseVndPrice('9.999.999.999,99'), 9999999999.99);
  });

  test('rejects malformed and non-finite listing price strings', () {
    for (final input in [
      '', 'NaN', 'Infinity', '-100', '1e5', '0x12', '50.00', '1..000',
      '1.00.000', '1.000 000', '1 00', '500đ00', '1,234.50', '1,234,5',
      '10.000.000.000', '10000000000',
    ]) {
      expect(Formatters.parseVndPrice(input), isNull, reason: input);
    }
  });

  test('controller rejects invalid prices before any backend work', () async {
    final controller = ProductController(_UnusableClient());
    for (final value in [
      double.nan, double.infinity, -1.0, 10000000000.0, 1.234,
    ]) {
      await expectLater(
        controller.createProduct(
          title: 'Test',
          description: 'Test',
          categoryId: 2,
          price: value,
          isFree: false,
          images: const [],
        ),
        throwsArgumentError,
      );
    }
  });
}