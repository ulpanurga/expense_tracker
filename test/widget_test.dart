import 'package:flutter_test/flutter_test.dart';
import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/utils/expense_stats.dart';
import 'package:expense_tracker/utils/formatters.dart';
import 'package:expense_tracker/utils/validators.dart';

void main() {
  final expenses = [
    Expense(id: '1', title: 'Обед', amount: 2500,
        category: ExpenseCategory.food, date: DateTime(2026, 12, 1)),
    Expense(id: '2', title: 'Такси', amount: 1500,
        category: ExpenseCategory.transport, date: DateTime(2026, 12, 3)),
    Expense(id: '3', title: 'Ужин', amount: 4000,
        category: ExpenseCategory.food, date: DateTime(2026, 12, 5)),
    Expense(id: '4', title: 'Кино', amount: 3000,
        category: ExpenseCategory.entertainment, date: DateTime(2026, 11, 20)),
  ];

  group('ExpenseStats', () {
    test('сумма всех расходов', () {
      expect(ExpenseStats.total(expenses), 11000);
    });

    test('фильтр по месяцу', () {
      final december = ExpenseStats.forMonth(expenses, DateTime(2026, 12));
      expect(december.length, 3);
    });

    test('суммы по категориям', () {
      final byCategory = ExpenseStats.totalsByCategory(expenses);
      expect(byCategory[ExpenseCategory.food], 6500);
      expect(byCategory.keys.first, ExpenseCategory.food); // самая большая
    });

    test('самый крупный расход', () {
      expect(ExpenseStats.biggest(expenses)?.title, 'Ужин');
    });
  });

  group('Validators', () {
    test('email', () {
      expect(Validators.email('test@mail.com'), isNull);
      expect(Validators.email('неправильный'), isNotNull);
    });

    test('пароль минимум 6 символов', () {
      expect(Validators.password('12345'), isNotNull);
      expect(Validators.password('123456'), isNull);
    });

    test('сумма должна быть больше 0', () {
      expect(Validators.amount('-5'), isNotNull);
      expect(Validators.amount('1500,50'), isNull);
    });
  });

  test('форматирование суммы', () {
    expect(formatMoney(1250000), '1 250 000 ₸');
  });
}