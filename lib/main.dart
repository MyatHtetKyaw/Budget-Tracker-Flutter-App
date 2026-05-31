import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const BudgetApp());
}

class BudgetApp extends StatelessWidget {
  const BudgetApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'THB Budget Tracker',
      theme: ThemeData(
        primarySwatch: Colors.green,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const BudgetScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({Key? key}) : super(key: key);

  @override
  _BudgetScreenState createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  double totalFunds = 0.0;
  List<Map<String, dynamic>> expenses = [];

  final TextEditingController fundController = TextEditingController();
  final TextEditingController expenseController = TextEditingController();
  final TextEditingController descController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Loads your saved history when the app opens
  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      totalFunds = prefs.getDouble('totalFunds') ?? 0.0;
      String? expensesString = prefs.getString('expenses');
      if (expensesString != null) {
        expenses = List<Map<String, dynamic>>.from(json.decode(expensesString));
      }
    });
  }

  // Saves your history to the phone's local storage
  Future<void> _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setDouble('totalFunds', totalFunds);
    prefs.setString('expenses', json.encode(expenses));
  }

  void _addFunds() {
    if (fundController.text.isNotEmpty) {
      setState(() {
        totalFunds += double.parse(fundController.text);
        fundController.clear();
      });
      _saveData();
    }
  }

  void _addExpense() {
    if (expenseController.text.isNotEmpty) {
      setState(() {
        expenses.insert(0, {
          'amount': double.parse(expenseController.text),
          'desc': descController.text.isEmpty ? 'Expense' : descController.text,
          'date': DateTime.now()
              .toString()
              .substring(0, 10), // Saves the current date
        });
        expenseController.clear();
        descController.clear();
      });
      _saveData();
    }
  }

  // Calculates what you have left
  double get remainingBalance {
    double spent = expenses.fold(0, (sum, item) => sum + item['amount']);
    return totalFunds - spent;
  }

  // Allows you to reset for a new month
  void _startNewMonth() {
    setState(() {
      totalFunds = 0.0;
      expenses.clear();
    });
    _saveData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monthly Budget (THB)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Start New Month',
            onPressed: _startNewMonth,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Balance Display
            const Text('Remaining Balance',
                style: TextStyle(fontSize: 18, color: Colors.grey)),
            Text(
              '฿${remainingBalance.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: remainingBalance >= 0 ? Colors.green[700] : Colors.red,
              ),
            ),
            const SizedBox(height: 20),

            // Add Funds Section
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: fundController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Add Current Month Funds (฿)',
                        border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addFunds,
                  style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20)),
                  child: const Text('Add'),
                )
              ],
            ),
            const SizedBox(height: 15),

            // Add Expense Section
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: descController,
                    decoration: const InputDecoration(
                        labelText: 'What did you buy?',
                        border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 1,
                  child: TextField(
                    controller: expenseController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Amount (฿)', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _addExpense,
                style:
                    ElevatedButton.styleFrom(backgroundColor: Colors.red[400]),
                child: const Text('Log Expense',
                    style: TextStyle(color: Colors.white)),
              ),
            ),
            const SizedBox(height: 20),

            // History List
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Expense History',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ),
            const Divider(),
            Expanded(
              child: ListView.builder(
                itemCount: expenses.length,
                itemBuilder: (context, index) {
                  final item = expenses[index];
                  return Card(
                    child: ListTile(
                      title: Text(item['desc']),
                      subtitle: Text(item['date']),
                      trailing: Text(
                        '- ฿${item['amount'].toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            fontSize: 16),
                      ),
                    ),
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}
