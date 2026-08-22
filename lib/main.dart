import 'package:flutter/material.dart';

void main() => runApp(const SeloApp());

class SeloApp extends StatelessWidget {
  const SeloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Selo Shop Manager',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const DashboardScreen(),
    );
  }
}

// Model for Sales / Expenses
class TransactionItem {
  final String id;
  final String shopName;
  final String type; // 'income' or 'expense'
  final double amount;
  final DateTime date;

  TransactionItem({
    required this.id,
    required this.shopName,
    required this.type,
    required this.amount,
    required this.date,
  });
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // Demo State
  String userRole = 'Admin'; // Toggle between 'Admin' and 'Employee'
  String selectedShop = 'All Shops';
  List<String> shops = ['All Shops', 'Shop A - Electronics', 'Shop B - Beauty'];
  
  final List<TransactionItem> _transactions = [
    TransactionItem(id: '1', shopName: 'Shop A - Electronics', type: 'income', amount: 150.0, date: DateTime.now()),
    TransactionItem(id: '2', shopName: 'Shop B - Beauty', type: 'expense', amount: 45.0, date: DateTime.now()),
  ];

  // Financial Calculations
  double get totalIncome => _transactions
      .where((t) => t.type == 'income' && (selectedShop == 'All Shops' || t.shopName == selectedShop))
      .fold(0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((t) => t.type == 'expense' && (selectedShop == 'All Shops' || t.shopName == selectedShop))
      .fold(0, (sum, item) => sum + item.amount);

  double get netProfit => totalIncome - totalExpense;

  void _addShop(String shopName) {
    setState(() {
      shops.add(shopName);
    });
  }

  void _addTransaction(String type, double amount) {
    setState(() {
      _transactions.add(TransactionItem(
        id: DateTime.now().toString(),
        shopName: selectedShop == 'All Shops' ? shops[1] : selectedShop,
        type: type,
        amount: amount,
        date: DateTime.now(),
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Selo ($userRole)'),
        actions: [
          DropdownButton<String>(
            value: userRole,
            underline: const SizedBox(),
            items: ['Admin', 'Employee'].map((role) {
              return DropdownMenuItem(value: role, child: Text(role));
            }).toList(),
            onChanged: (val) => setState(() => userRole = val!),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Shop Selector
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                DropdownButton<String>(
                  value: selectedShop,
                  items: shops.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                  onChanged: (val) => setState(() => selectedShop = val!),
                ),
                if (userRole == 'Admin')
                  ElevatedButton.icon(
                    onPressed: () => _showAddShopDialog(),
                    icon: const Icon(Icons.add),
                    label: const Text('New Shop'),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Financial Metrics Card (Admin view or Full view)
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text('Financial Summary ($selectedShop)', style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _metricTile('Income', '\$${totalIncome.toStringAsFixed(2)}', Colors.green),
                        _metricTile('Expenses', '\$${totalExpense.toStringAsFixed(2)}', Colors.red),
                        _metricTile('Net Profit/Loss', '\$${netProfit.toStringAsFixed(2)}', netProfit >= 0 ? Colors.blue : Colors.orange),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quick Actions
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    onPressed: () => _showTransactionDialog('income'),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: const Text('Record Sale'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                    onPressed: () => _showTransactionDialog('expense'),
                    icon: const Icon(Icons.remove_circle_outline),
                    label: const Text('Record Expense'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Recent Transactions List
            const Text('Recent Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _transactions.length,
              itemBuilder: (ctx, index) {
                final tx = _transactions[index];
                return ListTile(
                  leading: Icon(
                    tx.type == 'income' ? Icons.arrow_upward : Icons.arrow_downward,
                    color: tx.type == 'income' ? Colors.green : Colors.red,
                  ),
                  title: Text('${tx.shopName}: \$${tx.amount.toStringAsFixed(2)}'),
                  subtitle: Text(tx.date.toString().substring(0, 16)),
                  trailing: Chip(
                    label: Text(tx.type.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 10)),
                    backgroundColor: tx.type == 'income' ? Colors.green : Colors.red,
                  ),
                );
              },
            )
          ],
        ),
      ),
    );
  }

  Widget _metricTile(String title, String value, Color color) {
    return Column(
      children: [
        Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  void _showAddShopDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add New Shop'),
        content: TextField(controller: controller, decoration: const InputDecoration(labelText: 'Shop Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                _addShop(controller.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Add'),
          )
        ],
      ),
    );
  }

  void _showTransactionDialog(String type) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Record ${type.toUpperCase()}'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Amount'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final val = double.tryParse(controller.text);
              if (val != null) {
                _addTransaction(type, val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          )
        ],
      ),
    );
  }
}
