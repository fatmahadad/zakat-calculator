import 'package:flutter_test/flutter_test.dart';
import 'package:zakat_calculator/logic/zakat.dart';

void main() {
  test('nothing entered means no zakat', () {
    final ZakatResult result = calculateZakat(const ZakatInput());
    expect(result.zakat, 0);
    expect(result.nisabKnown, isFalse);
  });

  test('cash below the silver nisab pays nothing', () {
    final ZakatResult result = calculateZakat(
      const ZakatInput(cash: 5000, silverPricePerGram: 40),
    );
    expect(result.nisab, 595 * 40);
    expect(result.netWorth, 5000);
    expect(result.isDue, isFalse);
    expect(result.zakat, 0);
  });

  test('cash above the silver nisab pays one fortieth', () {
    final ZakatResult result = calculateZakat(
      const ZakatInput(cash: 50000, silverPricePerGram: 40),
    );
    expect(result.nisabKnown, isTrue);
    expect(result.isDue, isTrue);
    expect(result.zakat, closeTo(1250, 0.001));
  });

  test('debts come off before the zakat is worked out', () {
    final ZakatResult result = calculateZakat(
      const ZakatInput(cash: 60000, debts: 40000, silverPricePerGram: 40),
    );
    expect(result.netWorth, 20000);
    expect(result.isDue, isFalse);
    expect(result.zakat, 0);
  });

  test('gold is counted at the price given for the gram', () {
    final ZakatResult result = calculateZakat(
      const ZakatInput(
        goldGrams: 100,
        goldPricePerGram: 3000,
        useSilverNisab: false,
      ),
    );
    expect(result.goldValue, 300000);
    expect(result.nisab, 85 * 3000);
    expect(result.zakat, closeTo(7500, 0.001));
  });

  test('the gold nisab can be chosen instead of silver', () {
    final ZakatResult result = calculateZakat(
      const ZakatInput(
        cash: 40000,
        goldPricePerGram: 3000,
        silverPricePerGram: 40,
        useSilverNisab: false,
      ),
    );
    expect(result.nisab, 255000);
    expect(result.isDue, isFalse);
  });

  test('money format groups thousands', () {
    expect(formatMoney(1234567.5), '1,234,567.50');
    expect(formatMoney(0), '0.00');
    expect(formatMoney(999), '999.00');
  });
}
