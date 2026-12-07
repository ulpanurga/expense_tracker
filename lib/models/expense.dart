import 'package:cloud_firestore/cloud_firestore.dart';

/// Категории расходов (enum с полями — ООП в Dart).
enum ExpenseCategory {
  food('Еда', '🍔'),
  transport('Транспорт', '🚌'),
  shopping('Покупки', '🛍'),
  entertainment('Развлечения', '🎬'),
  health('Здоровье', '💊'),
  other('Другое', '📦');

  final String title;
  final String emoji;

  const ExpenseCategory(this.title, this.emoji);

  /// Находим категорию по имени, которое хранится в Firestore.
  static ExpenseCategory fromName(String name) => ExpenseCategory.values
      .firstWhere((c) => c.name == name, orElse: () => ExpenseCategory.other);
}

/// Модель одного расхода.
class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
  });

  /// Объект -> Map (для сохранения в Firestore).
  Map<String, dynamic> toMap() => {
        'title': title,
        'amount': amount,
        'category': category.name,
        'date': Timestamp.fromDate(date),
      };

  /// Документ Firestore -> объект (именованный factory-конструктор).
  factory Expense.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Expense(
      id: doc.id,
      title: data['title'] as String? ?? '',
      amount: (data['amount'] as num).toDouble(),
      category: ExpenseCategory.fromName(data['category'] as String? ?? 'other'),
      date: (data['date'] as Timestamp).toDate(),
    );
  }
}
