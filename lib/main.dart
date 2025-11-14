import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/transaction_provider.dart';
import 'screens/home_screen.dart';
import 'screens/graph_screen.dart';
import 'screens/total_asset_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => TransactionProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  int _selectedIndex = 0;

  // ナビゲーションバーに対応した画面リスト
  final List<Widget> _screens = [
    const HomeScreen(),
    const GraphScreen(),
    const TotalAssetScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '家計簿アプリ',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.teal),
      home: Scaffold(
        body: _screens[_selectedIndex],
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            // 安全策：リスト外のインデックスをセットしない
            if (index >= 0 && index < _screens.length) {
              setState(() {
                _selectedIndex = index;
              });
            }
          },
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home), label: 'ホーム'),
            NavigationDestination(icon: Icon(Icons.bar_chart), label: 'グラフ'),
            NavigationDestination(
              icon: Icon(Icons.account_balance_wallet),
              label: '総資産',
            ),
          ],
        ),
      ),
    );
  }
}
