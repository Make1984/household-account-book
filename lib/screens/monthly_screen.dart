import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
//import '../models/transaction.dart';

class MonthlyScreen extends StatefulWidget {
  const MonthlyScreen({super.key});

  @override
  State<MonthlyScreen> createState() => _MonthlyScreenState();
}

class _MonthlyScreenState extends State<MonthlyScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    // 選択された月の取引だけ抽出
    final monthlyData =
        provider.transactions
            .where(
              (t) =>
                  t.date.year == _selectedMonth.year &&
                  t.date.month == _selectedMonth.month,
            )
            .toList();

    // 月の収支計算
    final income = monthlyData
        .where((t) => t.isIncome)
        .fold(0.0, (s, t) => s + t.amount);
    final expense = monthlyData
        .where((t) => !t.isIncome)
        .fold(0.0, (s, t) => s + t.amount);

    return Scaffold(
      appBar: AppBar(title: const Text("月別集計")),
      body: Column(
        children: [
          const SizedBox(height: 16),

          // 月選択ボタン
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left),
                onPressed: () {
                  setState(() {
                    _selectedMonth = DateTime(
                      _selectedMonth.year,
                      _selectedMonth.month - 1,
                    );
                  });
                },
              ),
              Text(
                "${_selectedMonth.year}年 ${_selectedMonth.month}月",
                style: const TextStyle(fontSize: 20),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () {
                  setState(() {
                    _selectedMonth = DateTime(
                      _selectedMonth.year,
                      _selectedMonth.month + 1,
                    );
                  });
                },
              ),
            ],
          ),

          const SizedBox(height: 16),

          // 集計カード
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Text("収入：${income.toStringAsFixed(0)} 円"),
                  Text("支出：${expense.toStringAsFixed(0)} 円"),
                  const SizedBox(height: 8),
                  Text(
                    "残高：${(income - expense).toStringAsFixed(0)} 円",
                    style: const TextStyle(fontSize: 20),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          Expanded(
            child:
                monthlyData.isEmpty
                    ? const Center(child: Text("この月のデータはありません"))
                    : ListView.builder(
                      itemCount: monthlyData.length,
                      itemBuilder: (context, index) {
                        final t = monthlyData[index];
                        return ListTile(
                          leading: Icon(
                            t.isIncome
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            color: t.isIncome ? Colors.green : Colors.red,
                          ),
                          title: Text(t.category),
                          subtitle: Text(
                            "${t.date.year}/${t.date.month}/${t.date.day}",
                          ),
                          trailing: Text(
                            "${t.amount.toStringAsFixed(0)} 円",
                            style: TextStyle(
                              color: t.isIncome ? Colors.green : Colors.red,
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
