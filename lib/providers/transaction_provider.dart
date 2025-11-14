import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction.dart';

class TransactionProvider with ChangeNotifier {
  final List<TransactionModel> _transactions = [];

  List<TransactionModel> get transactions => _transactions;

  TransactionProvider() {
    loadData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _transactions.map((t) => t.toJson()).toList();
    await prefs.setString('transactions', json.encode(jsonList));
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('transactions');
    if (data != null) {
      final List<dynamic> decoded = json.decode(data);
      _transactions.clear();
      _transactions.addAll(decoded.map((e) => TransactionModel.fromJson(e)));
      notifyListeners();
    }
  }

  void addTransaction(TransactionModel transaction) {
    _transactions.add(transaction);
    saveData();
    notifyListeners();
  }

  void deleteTransaction(int index) {
    _transactions.removeAt(index);
    saveData();
    notifyListeners();
  }

  void updateTransaction(int index, TransactionModel newTransaction) {
    _transactions[index] = newTransaction;
    saveData();
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => !t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;
}
