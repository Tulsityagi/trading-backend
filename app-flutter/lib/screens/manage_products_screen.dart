import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ManageProductsScreen extends StatefulWidget {
  const ManageProductsScreen({super.key});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  final ApiService _api = ApiService();
  bool _loading = false;
  List<dynamic> _pendingProducts = [];

  @override
  void initState() {
    super.initState();
    _fetchPendingProducts();
  }

  // 🔄 Fetch products with status = "PENDING"
  Future<void> _fetchPendingProducts() async {
    setState(() => _loading = true);
    try {
      final response = await _api.dio!.get('/admin/products/pending');
      setState(() {
        _pendingProducts = response.data;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Failed to load pending products: $e')),
      );
    } finally {
      setState(() => _loading = false);
    }
  }

  // ✅ Approve a product
  Future<void> _approveProduct(int id) async {
    try {
      await _api.dio!.put('/admin/products/$id/approve');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Product approved successfully")),
      );
      _fetchPendingProducts();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to approve: $e")));
    }
  }

  // 🚫 Reject a product
  Future<void> _rejectProduct(int id) async {
    try {
      await _api.dio!.put('/admin/products/$id/reject');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("🚫 Product rejected")));
      _fetchPendingProducts();
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to reject: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pending Product Approvals"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _fetchPendingProducts,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pendingProducts.isEmpty
          ? const Center(
              child: Text(
                "🎉 No pending products to review!",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _pendingProducts.length,
              itemBuilder: (context, index) {
                final product = _pendingProducts[index];
                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  child: ListTile(
                    leading: product['imageUrl'] != null
                        ? Image.network(
                            product['imageUrl'],
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                const Icon(Icons.image_not_supported),
                          )
                        : const Icon(Icons.shopping_bag, size: 40),
                    title: Text(product['name'] ?? "Unnamed Product"),
                    subtitle: Text(
                      product['description'] ?? "No description",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Wrap(
                      spacing: 8,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () => _approveProduct(product['id']),
                          icon: const Icon(Icons.check, size: 18),
                          label: const Text("Approve"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green.shade600,
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: () => _rejectProduct(product['id']),
                          icon: const Icon(Icons.close, size: 18),
                          label: const Text("Reject"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
