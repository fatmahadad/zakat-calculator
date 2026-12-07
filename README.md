# Zakat — حساب الزكاة

A small zakat calculator in Arabic. You enter your money, your gold and silver, and the price of a gram of each, and it works out whether you are above the nisab and what 2.5% of it comes to.

## What it does

- Adds up cash, investments, money owed to you, and the value of gold and silver.
- Takes your debts off that total first, then compares the result with the nisab: 595 grams of silver or 85 grams of gold at the price you entered. Silver is the default because it is the lower of the two.
- If you are above the nisab it shows the zakat due, one fortieth of the net amount, with the full breakdown.
- Says so plainly when the nisab cannot be worked out yet, for example before a gold or silver price is entered.

## Built with

Flutter and Dart, one screen, no packages beyond Flutter itself. The maths lives in `lib/logic/zakat.dart` so it can be tested without the UI.

```
lib/main.dart                    the app and the right-to-left wrapper
lib/logic/zakat.dart             the nisab and zakat maths, plus money formatting
lib/screens/calculator_screen.dart   the form and the result card
lib/widgets/amount_field.dart    the money field and number parsing
test/zakat_test.dart             tests for the maths
```

## Running it

```
flutter test
flutter run -d chrome
```

The web build is deployed to GitHub Pages by the workflow in `.github/workflows/main.yml`.
