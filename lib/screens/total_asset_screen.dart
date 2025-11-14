import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';

class TotalAssetScreen extends StatelessWidget {
  const TotalAssetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);
    final totalIncome = provider.totalIncome;
    final totalExpense = provider.totalExpense;
    final balance = provider.balance;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '総資産',
          style: TextStyle(
            color: Colors.black, // タイトル文字色
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.teal, // 背景色
        iconTheme: const IconThemeData(
          color: Colors.black, // アイコン色
        ),
      ),
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(32),
          elevation: 4,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  '総資産', // タイトルは黒色
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  '${balance.toInt()} 円', // 金額は青色
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        const Text('収入'),
                        Text(
                          '+${totalIncome.toInt()}円',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text('支出'),
                        Text(
                          '-${totalExpense.toInt()}円',
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
