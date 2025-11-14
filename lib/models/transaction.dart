class TransactionModel {
  final String category;
  final double amount;
  final bool isIncome;
  final DateTime date;

  TransactionModel({
    required this.category,
    required this.amount,
    required this.isIncome,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'category': category,
    'amount': amount,
    'isIncome': isIncome,
    'date': date.toIso8601String(),
  };

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        category: json['category'],
        amount: json['amount'],
        isIncome: json['isIncome'],
        date: DateTime.parse(json['date']),
      );
}
