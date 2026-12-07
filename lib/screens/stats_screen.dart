import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../utils/expense_stats.dart';
import '../utils/formatters.dart';

/// Статистика за месяц: итоги и расходы по категориям.
class StatsScreen extends StatelessWidget {
  final List<Expense> expenses;
  final DateTime month;

  const StatsScreen({super.key, required this.expenses, required this.month});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = ExpenseStats.total(expenses);
    final byCategory = ExpenseStats.totalsByCategory(expenses);
    final biggest = ExpenseStats.biggest(expenses);

    return Scaffold(
      appBar: AppBar(title: Text('Статистика: ${formatMonth(month)}')),
      body: expenses.isEmpty
          ? const Center(child: Text('Нет данных за этот месяц'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    _StatBox(label: 'Всего', value: formatMoney(total)),
                    _StatBox(label: 'Записей', value: '${expenses.length}'),
                    _StatBox(
                      label: 'Средний',
                      value: formatMoney(ExpenseStats.average(expenses)),
                    ),
                  ],
                ),
                if (biggest != null)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.trending_up),
                      title: const Text('Самый крупный расход'),
                      subtitle:
                          Text('${biggest.title} • ${formatDate(biggest.date)}'),
                      trailing: Text(formatMoney(biggest.amount),
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                const SizedBox(height: 16),
                Text('По категориям', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                ...byCategory.entries.map((entry) {
                  final share = total == 0 ? 0.0 : entry.value / total;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text('${entry.key.emoji} ${entry.key.title}'),
                            const Spacer(),
                            Text(
                              '${formatMoney(entry.value)} · '
                              '${(share * 100).toStringAsFixed(0)}%',
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: share,
                            minHeight: 8,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          child: Column(
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
