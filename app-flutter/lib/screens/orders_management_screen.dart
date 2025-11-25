import 'package:flutter/material.dart';
import '../services/api_service.dart';

class OrdersManagementScreen extends StatefulWidget {
  const OrdersManagementScreen({super.key});

  @override
  State<OrdersManagementScreen> createState() => _OrdersManagementScreenState();
}

class _OrdersManagementScreenState extends State<OrdersManagementScreen> {
  final ApiService _api = ApiService();
  List<dynamic> orders = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  /// ✅ Fetch all orders (Admin only)
  Future<void> _loadOrders() async {
    setState(() => _loading = true);
    try {
      final List<dynamic> res = await _api.getAllOrders();

      if (!mounted) return;
      setState(() {
        orders = res;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "❌ Failed to load orders: ${e.toString().contains('401') ? 'Unauthorized (Admin token required)' : e}",
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  /// ✅ Update order status via admin API
  Future<void> _updateStatus(int orderId, String status) async {
    try {
      await _api.updateOrderStatus(orderId, status);
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("✅ Order #$orderId updated to $status"),
          backgroundColor: Colors.green.shade600,
        ),
      );

      await _loadOrders();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("❌ Error updating order: $e"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Orders Management"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadOrders,
            tooltip: "Reload Orders",
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : orders.isEmpty
          ? const Center(
              child: Text(
                "No orders found",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadOrders,
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: orders.length,
                itemBuilder: (context, i) {
                  final o = orders[i];
                  final orderId = o['id'] ?? 'N/A';
                  final buyer = o['buyerName'] ?? 'Unknown';
                  final product = o['productName'] ?? 'N/A';
                  final quantity = o['quantity'] ?? 0;
                  final status = o['status'] ?? 'Pending';
                  final date =
                      o['createdAt']?.toString().split('T').first ?? '';

                  return Card(
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      title: Text(
                        "Order #$orderId",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("👤 Buyer: $buyer"),
                            Text("📦 Product: $product"),
                            Text("🧮 Quantity: $quantity"),
                            Text("📅 Date: $date"),
                            const SizedBox(height: 4),
                            Text(
                              "📌 Status: $status",
                              style: TextStyle(
                                color: status == 'DELIVERED'
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        icon: const Icon(Icons.more_vert),
                        onSelected: (status) => _updateStatus(o['id'], status),
                        itemBuilder: (context) => const [
                          PopupMenuItem(
                            value: 'PENDING',
                            child: Text('Pending'),
                          ),
                          PopupMenuItem(
                            value: 'APPROVED',
                            child: Text('Approved'),
                          ),
                          PopupMenuItem(
                            value: 'SHIPPED',
                            child: Text('Shipped'),
                          ),
                          PopupMenuItem(
                            value: 'DELIVERED',
                            child: Text('Delivered'),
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
