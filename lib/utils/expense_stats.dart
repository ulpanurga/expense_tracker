import '../models/expense.dart';

/// Подсчёты по расходам — функциональный стиль:
/// where, map, fold, reduce, sort, toSet.
class ExpenseStats {
  /// Сумма всех расходов (fold).
  static double total(List<Expense> list) =>
      list.fold(0.0, (sum, e) => sum + e.amount);

  /// Расходы за выбранный месяц (where).
  static List<Expense> forMonth(List<Expense> list, DateTime month) => list
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .toList();

  /// Фильтр по категории (null = все категории).
  static List<Expense> filterByCategory(
          List<Expense> list, ExpenseCategory? category) =>
      category == null ? list : list.where((e) => e.category == category).toList();

  /// Сумма по каждой категории (Map), отсортировано по убыванию.
  static Map<ExpenseCategory, double> totalsByCategory(List<Expense> list) {
    final map = <ExpenseCategory, double>{};
    for (final e in list) {
      map.update(e.category, (v) => v + e.amount, ifAbsent: () => e.amount);
    }
    final entries = map.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Map.fromEntries(entries);
  }

  /// Категории, которые встречаются в списке (Set — без повторов).
  static List<ExpenseCategory> usedCategories(List<Expense> list) {
    final Set<ExpenseCategory> set = list.map((e) => e.category).toSet();
    return set.toList()..sort((a, b) => a.index.compareTo(b.index));
  }

  /// Самый крупный расход (reduce).
  static Expense? biggest(List<Expense> list) => list.isEmpty
      ? null
      : list.reduce((a, b) => a.amount >= b.amount ? a : b);

  /// Средний расход.
  static double average(List<Expense> list) =>
      list.isEmpty ? 0 : total(list) / list.length;
}
