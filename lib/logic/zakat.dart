/// The zakat maths, kept away from the widgets so it can be tested on its own.
class ZakatInput {
  const ZakatInput({
    this.cash = 0,
    this.investments = 0,
    this.receivables = 0,
    this.debts = 0,
    this.goldGrams = 0,
    this.silverGrams = 0,
    this.goldPricePerGram = 0,
    this.silverPricePerGram = 0,
    this.useSilverNisab = true,
  });

  final double cash;
  final double investments;
  final double receivables;
  final double debts;
  final double goldGrams;
  final double silverGrams;
  final double goldPricePerGram;
  final double silverPricePerGram;

  /// Silver reaches the nisab at a lower value, so it is the safer of the two.
  final bool useSilverNisab;
}

/// 85 grams of gold, or 595 grams of silver.
const double goldNisabGrams = 85;
const double silverNisabGrams = 595;

/// One fortieth.
const double zakatRate = 0.025;

class ZakatResult {
  const ZakatResult({
    required this.goldValue,
    required this.silverValue,
    required this.totalAssets,
    required this.netWorth,
    required this.nisab,
    required this.zakat,
    required this.nisabKnown,
    required this.useSilverNisab,
  });

  final double goldValue;
  final double silverValue;
  final double totalAssets;
  final double netWorth;
  final double nisab;
  final double zakat;
  final bool nisabKnown;
  final bool useSilverNisab;

  bool get isDue => nisabKnown && netWorth >= nisab;
}

ZakatResult calculateZakat(ZakatInput input) {
  final double goldValue = input.goldGrams * input.goldPricePerGram;
  final double silverValue = input.silverGrams * input.silverPricePerGram;
  final double totalAssets =
      input.cash + input.investments + input.receivables + goldValue + silverValue;
  final double netWorth =
      (totalAssets - input.debts).clamp(0, double.infinity).toDouble();

  final double nisabGold = goldNisabGrams * input.goldPricePerGram;
  final double nisabSilver = silverNisabGrams * input.silverPricePerGram;
  final double nisab = input.useSilverNisab ? nisabSilver : nisabGold;
  final bool nisabKnown = nisab > 0;

  final double zakat =
      nisabKnown && netWorth >= nisab ? netWorth * zakatRate : 0;

  return ZakatResult(
    goldValue: goldValue,
    silverValue: silverValue,
    totalAssets: totalAssets,
    netWorth: netWorth,
    nisab: nisab,
    zakat: zakat,
    nisabKnown: nisabKnown,
    useSilverNisab: input.useSilverNisab,
  );
}

/// 1234567.5 becomes "1,234,567.50".
String formatMoney(double value) {
  final String fixed = value.toStringAsFixed(2);
  final int dot = fixed.indexOf('.');
  final String whole = fixed.substring(0, dot);
  final String decimals = fixed.substring(dot);
  final StringBuffer buffer = StringBuffer();
  for (int i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buffer.write(',');
    buffer.write(whole[i]);
  }
  return '$buffer$decimals';
}
