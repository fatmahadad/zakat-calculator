import 'package:flutter/material.dart';

import '../logic/zakat.dart';
import '../widgets/amount_field.dart';

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController _cash = TextEditingController();
  final TextEditingController _investments = TextEditingController();
  final TextEditingController _receivables = TextEditingController();
  final TextEditingController _debts = TextEditingController();
  final TextEditingController _goldGrams = TextEditingController();
  final TextEditingController _silverGrams = TextEditingController();
  final TextEditingController _goldPrice = TextEditingController();
  final TextEditingController _silverPrice = TextEditingController();

  bool _useSilverNisab = true;
  ZakatResult? _result;

  @override
  void dispose() {
    _cash.dispose();
    _investments.dispose();
    _receivables.dispose();
    _debts.dispose();
    _goldGrams.dispose();
    _silverGrams.dispose();
    _goldPrice.dispose();
    _silverPrice.dispose();
    super.dispose();
  }

  void _calculate() {
    FocusScope.of(context).unfocus();
    final ZakatInput input = ZakatInput(
      cash: parseAmount(_cash.text),
      investments: parseAmount(_investments.text),
      receivables: parseAmount(_receivables.text),
      debts: parseAmount(_debts.text),
      goldGrams: parseAmount(_goldGrams.text),
      silverGrams: parseAmount(_silverGrams.text),
      goldPricePerGram: parseAmount(_goldPrice.text),
      silverPricePerGram: parseAmount(_silverPrice.text),
      useSilverNisab: _useSilverNisab,
    );
    setState(() => _result = calculateZakat(input));
  }

  void _reset() {
    for (final TextEditingController controller in <TextEditingController>[
      _cash,
      _investments,
      _receivables,
      _debts,
      _goldGrams,
      _silverGrams,
      _goldPrice,
      _silverPrice,
    ]) {
      controller.clear();
    }
    setState(() {
      _result = null;
      _useSilverNisab = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('حاسبة الزكاة'),
        actions: <Widget>[
          IconButton(
            onPressed: _reset,
            tooltip: 'مسح الحقول',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            'أدخل أموالك، وسعر جرام الذهب والفضة، ونحسب لك النصاب والزكاة المستحقة.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'الأموال',
            children: <Widget>[
              AmountField(label: 'نقد وأرصدة البنوك', controller: _cash, suffix: 'جنيه'),
              const SizedBox(height: 12),
              AmountField(label: 'استثمارات وأسهم', controller: _investments, suffix: 'جنيه'),
              const SizedBox(height: 12),
              AmountField(label: 'فلوس لك عند الناس', controller: _receivables, suffix: 'جنيه'),
              const SizedBox(height: 12),
              AmountField(
                label: 'ديون عليك',
                controller: _debts,
                suffix: 'جنيه',
                helper: 'تُخصم من إجمالي أموالك قبل حساب الزكاة',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'الذهب والفضة',
            children: <Widget>[
              AmountField(label: 'وزن الذهب', controller: _goldGrams, suffix: 'جرام'),
              const SizedBox(height: 12),
              AmountField(label: 'سعر جرام الذهب', controller: _goldPrice, suffix: 'جنيه'),
              const SizedBox(height: 12),
              AmountField(label: 'وزن الفضة', controller: _silverGrams, suffix: 'جرام'),
              const SizedBox(height: 12),
              AmountField(label: 'سعر جرام الفضة', controller: _silverPrice, suffix: 'جنيه'),
            ],
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'النصاب',
            children: <Widget>[
              SegmentedButton<bool>(
                segments: const <ButtonSegment<bool>>[
                  ButtonSegment<bool>(
                    value: true,
                    label: Text('الفضة (٥٩٥ جرام)'),
                  ),
                  ButtonSegment<bool>(
                    value: false,
                    label: Text('الذهب (٨٥ جرام)'),
                  ),
                ],
                selected: <bool>{_useSilverNisab},
                onSelectionChanged: (Set<bool> selection) {
                  setState(() => _useSilverNisab = selection.first);
                  if (_result != null) _calculate();
                },
              ),
              const SizedBox(height: 8),
              Text(
                'نصاب الفضة أقل، فالأحوط أن تحسب به.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _calculate,
            icon: const Icon(Icons.calculate_outlined),
            label: const Text('احسب الزكاة'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
          const SizedBox(height: 20),
          if (_result != null) _ResultCard(result: _result!),
          const SizedBox(height: 24),
          Text(
            'النتيجة تقديرية، وللحالات الخاصة (تجارة، أرض، ديون مشكوك في تحصيلها) اسأل أهل العلم.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final ZakatResult result;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    if (!result.nisabKnown) {
      return Card(
        elevation: 0,
        color: theme.colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'أدخل سعر جرام الذهب أو الفضة الأول، عشان نعرف النصاب.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onErrorContainer,
            ),
          ),
        ),
      );
    }

    return Card(
      elevation: 0,
      color: result.isDue
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              result.isDue ? 'الزكاة واجبة عليك' : 'لم تصل إلى النصاب',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _row('قيمة الذهب', formatMoney(result.goldValue)),
            _row('قيمة الفضة', formatMoney(result.silverValue)),
            _row('إجمالي الأموال', formatMoney(result.totalAssets)),
            _row('النصاب', formatMoney(result.nisab)),
            const Divider(height: 20),
            _row('صافي المال', formatMoney(result.netWorth), bold: true),
            _row(
              'الزكاة المستحقة',
              '${formatMoney(result.zakat)} جنيه',
              bold: true,
              highlight: true,
            ),
            const SizedBox(height: 8),
            Text(
              'النسبة ٢.٥٪ من صافي المال اللي عدّى النصاب.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false, bool highlight = false}) {
    final TextStyle? style = TextStyle(
      fontWeight: bold ? FontWeight.bold : FontWeight.normal,
      fontSize: highlight ? 18 : 14,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          Text(label, style: style),
          Text(value, style: style),
        ],
      ),
    );
  }
}
