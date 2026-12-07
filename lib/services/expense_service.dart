import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/expense.dart';

/// Работа с расходами в Cloud Firestore.
/// Структура базы: users/{uid}/expenses/{expenseId}
class ExpenseService {
  final String uid;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  ExpenseService(this.uid);

  CollectionReference<Map<String, dynamic>> get _collection =>
      _db.collection('users').doc(uid).collection('expenses');

  /// Stream: список обновляется сам, когда данные в базе меняются.
  Stream<List<Expense>> watchExpenses() => _collection
      .orderBy('date', descending: true)
      .snapshots()
      .map((snapshot) => snapshot.docs.map(Expense.fromDoc).toList());

  Future<void> addExpense(Expense expense) => _collection.add(expense.toMap());

  Future<void> updateExpense(Expense expense) =>
      _collection.doc(expense.id).update(expense.toMap());

  Future<void> deleteExpense(String id) => _collection.doc(id).delete();
}
