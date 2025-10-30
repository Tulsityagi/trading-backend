import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  List<dynamic> orders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  Future<void> fetchOrders() async {
    setState(() => loading = true);
    orders = await ApiService().getSellerOrders();
    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return orders.isEmpty
        ? const Center(child: Text("No orders yet"))
        : ListView.builder(
      itemCount: orders.length,
      itemBuilder: (context, index) {
        final order = orders[index];
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text(order['sellerListing']['product']['name']),
            subtitle: Text(
                "Quantity: ${order['quantity']} | Status: ${order['status']}"),
          ),
        );
      },
    );
  }
}
