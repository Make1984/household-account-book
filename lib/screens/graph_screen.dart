import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/transaction_provider.dart';
//import '../models/transaction.dart';

class GraphScreen extends StatefulWidget {
  const GraphScreen({super.key});

  @override
  State<GraphScreen> createState() => _GraphScreenState();
}

class _GraphScreenState extends State<GraphScreen> {
  DateTime selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    // 月ごとのトランザクションを抽出
    final monthlyTransactions =
        provider.transactions
            .where(
              (t) =>
                  t.date.year == selectedMonth.year &&
                  t.date.month == selectedMonth.month,
            )
            .toList();

    // 収入・支出を分ける
    final incomeTransactions =
        monthlyTransactions.where((t) => t.isIncome).toList();
    final expenseTransactions =
        monthlyTransactions.where((t) => !t.isIncome).toList();

    final totalIncome = incomeTransactions.fold(
      0.0,
      (sum, t) => sum + t.amount,
    );
    final totalExpense = expenseTransactions.fold(
      0.0,
      (sum, t) => sum + t.amount,
    );

    // 円グラフのセクション
    List<PieChartSectionData> pieSections() => [
      PieChartSectionData(
        color: Colors.green,
        value: totalIncome,
        title: '収入\n${totalIncome.toInt()}円',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
      PieChartSectionData(
        color: Colors.red,
        value: totalExpense,
        title: '支出\n${totalExpense.toInt()}円',
        radius: 80,
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    ];

    // タイトル＋区切り線
    Widget buildSectionTitle(String title) {
      return Column(
        children: [
          Center(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          const Divider(thickness: 2, height: 16),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '円グラフ',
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 月選択ボタン
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      selectedMonth = DateTime(
                        selectedMonth.year,
                        selectedMonth.month - 1,
                      );
                    });
                  },
                ),
                Text(
                  '${selectedMonth.year}年 ${selectedMonth.month}月',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      selectedMonth = DateTime(
                        selectedMonth.year,
                        selectedMonth.month + 1,
                      );
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 円グラフ
            Center(
              child: SizedBox(
                height: 250,
                child: PieChart(
                  PieChartData(
                    sections: pieSections(),
                    sectionsSpace: 2,
                    centerSpaceRadius: 50,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 収入リスト
            buildSectionTitle('収入'),
            ListView.builder(
              itemCount: incomeTransactions.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final t = incomeTransactions[index];
                return ListTile(
                  title: Text(
                    t.category,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(t.date.toLocal().toString().split(' ')[0]),
                  trailing: Text(
                    '+${t.amount.toInt()}円',
                    style: const TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                      fontSize: 16, // 金額を大きく
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            // 支出リスト
            buildSectionTitle('支出'),
            ListView.builder(
              itemCount: expenseTransactions.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemBuilder: (context, index) {
                final t = expenseTransactions[index];
                return ListTile(
                  title: Text(
                    t.category,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(t.date.toLocal().toString().split(' ')[0]),
                  trailing: Text(
                    '-${t.amount.toInt()}円',
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 16, // 金額を大きく
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
