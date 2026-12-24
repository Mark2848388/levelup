import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../life/life_store.dart';
import '../life/life_models.dart';
import '../theme/app_theme.dart';

class FinanceScreen extends StatelessWidget {
  const FinanceScreen({super.key});

  Future<void> _addEntry(BuildContext context) async {
    final title = TextEditingController();
    final amount = TextEditingController();
    var category = 'Покупки';
    var isIncome = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surface,
          title: const Text('Новая операция'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: title, onChanged: (_) => setDialogState(() {}), decoration: const InputDecoration(labelText: 'Название')),
              const SizedBox(height: 10),
              TextField(controller: amount, onChanged: (_) => setDialogState(() {}), keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Сумма')),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: category,
                decoration: const InputDecoration(labelText: 'Категория'),
                items: const ['Покупки', 'Еда', 'Транспорт', 'Развлечения', 'Здоровье', 'Учёба', 'Зарплата', 'Подарок', 'Другое']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
                onChanged: (v) => setDialogState(() => category = v ?? 'Другое'),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Это доход'),
                value: isIncome,
                onChanged: (v) => setDialogState(() => isIncome = v),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Отмена')),
            FilledButton(
              onPressed: title.text.trim().isEmpty || (double.tryParse(amount.text.replaceAll(',', '.')) ?? 0) <= 0
                  ? null
                  : () => Navigator.pop(dialogContext, true),
              child: const Text('Добавить'),
            ),
          ],
        ),
      ),
    );

    if (saved == true && context.mounted) {
      await context.read<LifeStore>().addMoneyEntry(
        title: title.text,
        category: category,
        amount: double.parse(amount.text.replaceAll(',', '.')),
        isIncome: isIncome,
      );
    }
    title.dispose();
    amount.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LifeStore>();
    final balance = store.currentMonthIncome - store.currentMonthExpenses;
    final entries = store.moneyEntries.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Финансы')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addEntry(context),
        icon: const Icon(Icons.add),
        label: const Text('Операция'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 100),
        children: [
          Text(DateFormat('MMMM yyyy').format(DateTime.now()), style: const TextStyle(color: AppColors.textMuted)),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF1E9B71), Color(0xFF145B52)]),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Баланс за месяц', style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 6),
              Text('${balance.toStringAsFixed(2)} €', style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: _total('Доходы', store.currentMonthIncome, Icons.arrow_downward)),
                Expanded(child: _total('Расходы', store.currentMonthExpenses, Icons.arrow_upward)),
              ]),
            ]),
          ),
          const SizedBox(height: 22),
          const Text('История операций', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          if (entries.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 34),
              child: Column(children: [
                Icon(Icons.receipt_long_outlined, size: 36, color: AppColors.textMuted),
                SizedBox(height: 10),
                Text('Операций пока нет', style: TextStyle(fontWeight: FontWeight.w700)),
                SizedBox(height: 4),
                Text('Добавь доход или расход — статистика появится здесь.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted)),
              ]),
            )
          else
            ...entries.map((entry) => _entryTile(context, entry)),
        ],
      ),
    );
  }

  Widget _total(String title, double value, IconData icon) => Row(children: [
    Icon(icon, size: 17, color: Colors.white70),
    const SizedBox(width: 6),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(color: Colors.white70, fontSize: 12)),
      Text('${value.toStringAsFixed(2)} €', style: const TextStyle(fontWeight: FontWeight.w700)),
    ]),
  ]);

  Widget _entryTile(BuildContext context, MoneyEntry entry) => Dismissible(
    key: ValueKey(entry.id),
    direction: DismissDirection.endToStart,
    background: Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 18),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.danger.withOpacity(.18), borderRadius: BorderRadius.circular(14)),
      child: const Icon(Icons.delete_outline, color: AppColors.danger),
    ),
    onDismissed: (_) => context.read<LifeStore>().deleteMoneyEntry(entry.id),
    child: Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (entry.isIncome ? AppColors.success : AppColors.danger).withOpacity(.14),
          child: Icon(entry.isIncome ? Icons.south_west : Icons.north_east, color: entry.isIncome ? AppColors.success : AppColors.danger),
        ),
        title: Text(entry.title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('${entry.category} · ${DateFormat('dd.MM.yyyy').format(entry.createdAt)}', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        trailing: Text('${entry.isIncome ? '+' : '−'}${entry.amount.toStringAsFixed(2)} €', style: TextStyle(fontWeight: FontWeight.w800, color: entry.isIncome ? AppColors.success : AppColors.textPrimary)),
      ),
    ),
  );
}
