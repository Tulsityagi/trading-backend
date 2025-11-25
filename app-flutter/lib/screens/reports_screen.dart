import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  bool loading = true;
  String? error;
  Map<String, dynamic>? reportData;

  @override
  void initState() {
    super.initState();
    _fetchReports();
  }

  Future<void> _fetchReports() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final auth = context.read<AuthProvider>();
      final token = await auth.authService.getToken();
      final response = await Dio().get(
        "http://16.16.207.179:8080/api/admin/reports",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      setState(() {
        reportData = response.data;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports & Insights"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(child: Text("❌ Failed to load reports:\n$error"))
          : reportData == null
          ? const Center(child: Text("No data available"))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.count(
                crossAxisCount: MediaQuery.of(context).size.width < 600 ? 2 : 3,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _reportCard(
                    "Total Users",
                    reportData!['totalUsers']?.toString() ?? "0",
                  ),
                  _reportCard(
                    "Total Products",
                    reportData!['totalProducts']?.toString() ?? "0",
                  ),
                  _reportCard(
                    "Total Orders",
                    reportData!['totalOrders']?.toString() ?? "0",
                  ),
                  _reportCard(
                    "Admins",
                    reportData!['adminCount']?.toString() ?? "0",
                  ),
                  _reportCard(
                    "Sellers",
                    reportData!['sellerCount']?.toString() ?? "0",
                  ),
                  _reportCard(
                    "Buyers",
                    reportData!['buyerCount']?.toString() ?? "0",
                  ),
                ],
              ),
            ),
    );
  }

  Widget _reportCard(String title, String value) {
    return Card(
      elevation: 4,
      shadowColor: Colors.blue.shade100,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            colors: [Colors.blue.shade50, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }
}
