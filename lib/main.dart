import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ExpenseHome(),
    );
  }
}

class ExpenseHome extends StatefulWidget {
  @override
  State<ExpenseHome> createState() => _ExpenseHomeState();
}

class _ExpenseHomeState extends State<ExpenseHome> {
  List<Map<String, dynamic>> expenses = [];

  final titleController = TextEditingController();
  final amountController = TextEditingController();
  String selectedCategory = "Food";

  final categories = ["Food", "Travel", "Shopping"];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void saveData() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString("expenses", jsonEncode(expenses));
  }

  void loadData() async {
    final prefs = await SharedPreferences.getInstance();
    String? data = prefs.getString("expenses");

    if (data != null) {
      setState(() {
        expenses = List<Map<String, dynamic>>.from(jsonDecode(data));
      });
    }
  }

  void addExpense() {
    String title = titleController.text;
    double amount = double.tryParse(amountController.text) ?? 0;

    if (title.isEmpty || amount <= 0) return;

    setState(() {
      expenses.add({
        "title": title,
        "amount": amount,
        "category": selectedCategory,
      });
    });

    saveData();

    titleController.clear();
    amountController.clear();
  }

  void deleteExpense(int index) {
    setState(() {
      expenses.removeAt(index);
    });
    saveData();
  }

  double get total {
    return expenses.fold(0, (sum, item) => sum + item["amount"]);
  }

  Map<String, double> getCategoryTotals() {
    Map<String, double> data = {
      "Food": 0,
      "Travel": 0,
      "Shopping": 0,
    };

    for (var exp in expenses) {
      data[exp["category"]] =
          data[exp["category"]]! + exp["amount"];
    }

    return data;
  }

  Color getCategoryColor(String category) {
    switch (category) {
      case "Food":
        return Colors.orange;
      case "Travel":
        return Colors.blue;
      case "Shopping":
        return Colors.pink;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryData = getCategoryTotals();

    return Scaffold(
      appBar: AppBar(
        title: Text("Expense Tracker"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 10),

            // 🔥 TOTAL CARD
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.deepPurple, Colors.purpleAccent],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Total Balance",
                      style: TextStyle(color: Colors.white70)),
                  SizedBox(height: 5),
                  Text(
                    "₹${total.toStringAsFixed(2)}",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // 📊 CHART
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              height: 180,
              child: BarChart(
                BarChartData(
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(show: false),
                  gridData: FlGridData(show: false),
                  barGroups: categoryData.entries.map((entry) {
                    return BarChartGroupData(
                      x: categoryData.keys
                          .toList()
                          .indexOf(entry.key),
                      barRods: [
                        BarChartRodData(
                          toY: entry.value,
                          width: 20,
                          borderRadius: BorderRadius.circular(6),
                          color: Colors.deepPurple,
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            SizedBox(height: 20),

            // ✨ INPUT CARD
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade300,
                    blurRadius: 8,
                  )
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    decoration: InputDecoration(
                      labelText: "Title",
                      prefixIcon: Icon(Icons.title),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  SizedBox(height: 12),

                  TextField(
                    controller: amountController,
                    decoration: InputDecoration(
                      labelText: "Amount",
                      prefixIcon:
                          Icon(Icons.currency_rupee),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                    ),
                    keyboardType: TextInputType.number,
                  ),

                  SizedBox(height: 12),

                  DropdownButtonFormField(
                    value: selectedCategory,
                    decoration: InputDecoration(
                      labelText: "Category",
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(10),
                      ),
                    ),
                    items: categories
                        .map((cat) => DropdownMenuItem(
                            value: cat, child: Text(cat)))
                        .toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedCategory = value!;
                      });
                    },
                  ),

                  SizedBox(height: 15),

                  ElevatedButton(
                    onPressed: addExpense,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      minimumSize:
                          Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(12),
                      ),
                    ),
                    child: Text("Add Expense"),
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // 📋 EXPENSE LIST TITLE
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Recent Expenses",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold),
              ),
            ),

            // 📋 LIST
            ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: expenses.length,
              itemBuilder: (ctx, index) {
                final exp = expenses[index];

                return Container(
                  margin: EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.shade200,
                        blurRadius: 4,
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor:
                                getCategoryColor(
                                    exp["category"]),
                            child: Icon(Icons.wallet,
                                color: Colors.white),
                          ),
                          SizedBox(width: 10),
                          Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                exp["title"],
                                style: TextStyle(
                                    fontWeight:
                                        FontWeight.bold),
                              ),
                              Text(
                                exp["category"],
                                style: TextStyle(
                                    color: Colors.grey),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Text(
                            "₹${exp["amount"]}",
                            style: TextStyle(
                                fontWeight:
                                    FontWeight.bold),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete,
                                color: Colors.red),
                            onPressed: () =>
                                deleteExpense(index),
                          )
                        ],
                      )
                    ],
                  ),
                );
              },
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}