import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _selectedMonth = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<TransactionProvider>(context);

    // 月ごとの取引を抽出
    final monthlyTransactions =
        provider.transactions
            .where(
              (t) =>
                  t.date.year == _selectedMonth.year &&
                  t.date.month == _selectedMonth.month,
            )
            .toList();

    // 日付降順にソート
    monthlyTransactions.sort((a, b) => b.date.compareTo(a.date));

    final incomeList = monthlyTransactions.where((t) => t.isIncome).toList();
    final expenseList = monthlyTransactions.where((t) => !t.isIncome).toList();

    final totalIncome = incomeList.fold(0.0, (sum, t) => sum + t.amount);
    final totalExpense = expenseList.fold(0.0, (sum, t) => sum + t.amount);
    final balance = totalIncome - totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '家計簿アプリ',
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
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 月別切替
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_left),
                  onPressed:
                      () => setState(() {
                        _selectedMonth = DateTime(
                          _selectedMonth.year,
                          _selectedMonth.month - 1,
                        );
                      }),
                ),
                Text(
                  "${_selectedMonth.year}年 ${_selectedMonth.month}月",
                  style: const TextStyle(fontSize: 18),
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_right),
                  onPressed:
                      () => setState(() {
                        _selectedMonth = DateTime(
                          _selectedMonth.year,
                          _selectedMonth.month + 1,
                        );
                      }),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // 収入・支出・合計カード
            Card(
              margin: const EdgeInsets.symmetric(vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [const Text("収入"), Text("$totalIncome 円")],
                    ),
                    Column(
                      children: [const Text("支出"), Text("$totalExpense 円")],
                    ),
                    Column(children: [const Text("合計"), Text("$balance 円")]),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // 収入リスト
            Align(
              alignment: Alignment.center,
              child: const Text(
                "収入",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            ...incomeList.asMap().entries.map((entry) {
              final t = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    // 左側: カテゴリ・日付・金額
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.category),
                          Text(
                            t.date.toString().split(" ")[0],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            "+${t.amount}円",
                            style: const TextStyle(color: Colors.green),
                          ),
                        ],
                      ),
                    ),
                    // 右側: 編集アイコン
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => AddTransactionScreen(
                                  editIndex: provider.transactions.indexOf(t),
                                  editTransaction: t,
                                ),
                          ),
                        );
                      },
                    ),
                    // 右側: 削除アイコン
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder:
                              (_) => AlertDialog(
                                title: const Text('削除確認'),
                                content: const Text('この収支を削除しますか？'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('キャンセル'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.deleteTransaction(
                                        provider.transactions.indexOf(t),
                                      );
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      '削除',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),

            // 支出リスト
            Align(
              alignment: Alignment.center,
              child: const Text(
                "支出",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const Divider(),
            ...expenseList.asMap().entries.map((entry) {
              final t = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(t.category),
                          Text(
                            t.date.toString().split(" ")[0],
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                          Text(
                            "-${t.amount}円",
                            style: const TextStyle(color: Colors.red),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (_) => AddTransactionScreen(
                                  editIndex: provider.transactions.indexOf(t),
                                  editTransaction: t,
                                ),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder:
                              (_) => AlertDialog(
                                title: const Text('削除確認'),
                                content: const Text('この収支を削除しますか？'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('キャンセル'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.deleteTransaction(
                                        provider.transactions.indexOf(t),
                                      );
                                      Navigator.pop(context);
                                    },
                                    child: const Text(
                                      '削除',
                                      style: TextStyle(color: Colors.red),
                                    ),
                                  ),
                                ],
                              ),
                        );
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
