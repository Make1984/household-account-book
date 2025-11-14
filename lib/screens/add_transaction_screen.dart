import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';

class AddTransactionScreen extends StatefulWidget {
  final int? editIndex;
  final TransactionModel? editTransaction;

  const AddTransactionScreen({super.key, this.editIndex, this.editTransaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  String _category = '';
  double _amount = 0;
  bool _isIncome = true;
  DateTime _selectedDate = DateTime.now();
  final List<String> _typeOptions = ['収入', '支出'];

  @override
  void initState() {
    super.initState();
    if (widget.editTransaction != null) {
      _category = widget.editTransaction!.category;
      _amount = widget.editTransaction!.amount;
      _isIncome = widget.editTransaction!.isIncome;
      _selectedDate = widget.editTransaction!.date;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editTransaction != null;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(title: Text(isEdit ? '収支を編集' : '収支を追加')),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  initialValue: _amount != 0 ? _amount.toString() : '',
                  decoration: const InputDecoration(labelText: '金額（円,半角）'),
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator:
                      (v) => v == null || v.isEmpty ? '金額を入力してください' : null,
                  onSaved: (v) => _amount = double.parse(v!),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  initialValue: _category,
                  decoration: const InputDecoration(labelText: 'カテゴリ'),
                  validator:
                      (v) => v == null || v.isEmpty ? 'カテゴリを入力してください' : null,
                  onSaved: (v) => _category = v!,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text('種類：'),
                    const SizedBox(width: 16),
                    DropdownButton<String>(
                      value: _isIncome ? '収入' : '支出',
                      items:
                          _typeOptions
                              .map(
                                (type) => DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                ),
                              )
                              .toList(),
                      onChanged: (v) => setState(() => _isIncome = v == '収入'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Text("日付："),
                    TextButton(
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: _selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedDate = picked;
                          });
                        }
                      },
                      child: Text(
                        "${_selectedDate.year}/${_selectedDate.month}/${_selectedDate.day}",
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      _formKey.currentState!.save();

                      final newData = TransactionModel(
                        category: _category,
                        amount: _amount,
                        isIncome: _isIncome,
                        date: _selectedDate,
                      );

                      final provider = Provider.of<TransactionProvider>(
                        context,
                        listen: false,
                      );
                      if (isEdit) {
                        provider.updateTransaction(widget.editIndex!, newData);
                      } else {
                        provider.addTransaction(newData);
                      }

                      Navigator.pop(context);
                    }
                  },
                  child: Text(isEdit ? '更新する' : '追加'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
