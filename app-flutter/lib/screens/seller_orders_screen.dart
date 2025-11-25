import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SellerOrdersScreen extends StatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  State<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends State<SellerOrdersScreen> {
  final ApiService _api = ApiService();
  List orders = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    try {
      final res = await _api.getSellerOrders();
      setState(() {
        orders = res;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to load orders: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders Received"),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadOrders,
        child: orders.isEmpty
            ? const Center(
                child: Text(
                  "No orders yet.",
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: orders.length,
                itemBuilder: (_, i) {
                  final order = orders[i];
                  final product = order['product'] ?? {};
                  final buyer = order['buyer'] ?? {};

                  final productName = product['name'] ?? "Unknown Product";
                  final imageUrl =
                      product['imageUrl'] ?? "https://via.placeholder.com/120";
                  final buyerName = buyer['username'] ?? "Unknown Buyer";
                  final qty = order['quantity'] ?? 0;
                  final price = order['totalPrice'] ?? 0;
                  final status = order['status'] ?? "PENDING";
                  final orderDate = order['orderDate']?.toString().split(
                    "T",
                  )[0];

                  return Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          imageUrl,
                          width: 55,
                          height: 55,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              const Icon(Icons.image_not_supported),
                        ),
                      ),
                      title: Text(
                        productName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        "👤 Buyer: $buyerName\n🛒 Qty: $qty • ₹$price\n📦 Status: $status${orderDate != null ? "\n🗓️ $orderDate" : ""}",
                        style: const TextStyle(height: 1.4),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'markShipped') {
                            await _api.updateOrderStatus(
                              order['id'],
                              'SHIPPED',
                            );
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text("✅ Order marked as shipped"),
                              ),
                            );
                            _loadOrders(); // refresh list
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'markShipped',
                            child: Row(
                              children: [
                                Icon(Icons.local_shipping, color: Colors.green),
                                SizedBox(width: 8),
                                Text("Mark as Shipped"),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
