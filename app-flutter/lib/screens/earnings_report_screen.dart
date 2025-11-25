import 'package:flutter/material.dart';

class EarningsReportScreen extends StatelessWidget {
  const EarningsReportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Earnings Report"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          "Earnings report feature coming soon!",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
