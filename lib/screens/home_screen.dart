import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../models/expense.dart';
import '../services/auth_service.dart';
import '../services/expense_service.dart';
import '../utils/expense_stats.dart';
import '../utils/formatters.dart';
import 'add_expense_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  final User user;

  const HomeScreen({super.key, required this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  late final ExpenseService _service;
  late final Stream<List<Expense>> _stream;

  DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  ExpenseCategory? _filter;

  @override
  void initState() {
    super.initState();
    _service = ExpenseService(widget.user.uid);
    _stream = _service.watchExpenses(); // создаём поток один раз
  }

  void _changeMonth(int delta) {
    setState(() {
      _month = DateTime(_month.year, _month.month + delta);
      _filter = null;
    });
  }

  void _openForm([Expense? expense]) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(service: _service, expense: expense),
      ),
    );
  }

  Future<bool> _confirm(String title, String text) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Отмена'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Да'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _logout() async {
    if (await _confirm('Выход', 'Выйти из аккаунта?')) {
      await _auth.logout();
    }
  }

  Future<void> _delete(Expense expense) async {
    if (await _confirm('Удалить расход?', '«${expense.title}» будет удалён.')) {
      await _service.deleteExpense(expense.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Expense>>(
      stream: _stream,
      builder: (context, snapshot) {
        final all = snapshot.data ?? [];
        final monthList = ExpenseStats.forMonth(all, _month);
        final usedCategories = ExpenseStats.usedCategories(monthList);
        final filter = usedCategories.contains(_filter) ? _filter : null;
        final visible = ExpenseStats.filterByCategory(monthList, filter);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Мои расходы'),
            actions: [
              IconButton(
                tooltip: 'Статистика',
                icon: const Icon(Icons.pie_chart_outline),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        StatsScreen(expenses: monthList, month: _month),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Выйти',
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
            label: const Text('Добавить'),
          ),
          body: _buildBody(snapshot, monthList, usedCategories, filter, visible),
        );
      },
    );
  }

  Widget _buildBody(
    AsyncSnapshot<List<Expense>> snapshot,
    List<Expense> monthList,
    List<ExpenseCategory> usedCategories,
    ExpenseCategory? filter,
    List<Expense> visible,
  ) {
    if (snapshot.hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text('Ошибка загрузки: ${snapshot.error}'),
        ),
      );
    }
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        _buildMonthSelector(),
        _buildTotalCard(monthList),
        if (usedCategories.isNotEmpty) _buildFilter(usedCategories, filter),
        Expanded(
          child: visible.isEmpty
              ? const Center(child: Text('Расходов пока нет'))
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
                  itemCount: visible.length,
                  itemBuilder: (context, i) => _buildTile(visible[i]),
                ),
        ),
      ],
    );
  }

  Widget _buildMonthSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => _changeMonth(-1),
        ),
        Text(formatMonth(_month),
            style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          icon: const Icon(Icons.chevron_right),
          onPressed: () => _changeMonth(1),
        ),
      ],
    );
  }

  Widget _buildTotalCard(List<Expense> monthList) {
    final theme = Theme.of(context);
    final name = _auth.currentUser?.displayName;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (name != null && name.isNotEmpty)
              Text('Привет, $name!', style: theme.textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text('Потрачено за месяц', style: theme.textTheme.bodySmall),
            Text(
              formatMoney(ExpenseStats.total(monthList)),
              style: theme.textTheme.headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            Text('Записей: ${monthList.length}',
                style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _buildFilter(
      List<ExpenseCategory> categories, ExpenseCategory? selected) {
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: const Text('Все'),
              selected: selected == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
          ),
          ...categories.map(
            (c) => Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text('${c.emoji} ${c.title}'),
                selected: selected == c,
                onSelected: (_) => setState(() => _filter = c),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTile(Expense e) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(e.category.emoji)),
        title: Text(e.title),
        subtitle: Text('${e.category.title} • ${formatDate(e.date)}'),
        trailing: Text(
          formatMoney(e.amount),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onTap: () => _openForm(e), // редактировать
        onLongPress: () => _delete(e), // удалить
      ),
    );
  }
}
