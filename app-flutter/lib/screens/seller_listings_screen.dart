import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SellerListingsScreen extends StatefulWidget {
  const SellerListingsScreen({super.key});

  @override
  State<SellerListingsScreen> createState() => _SellerListingsScreenState();
}

class _SellerListingsScreenState extends State<SellerListingsScreen> {
  final ApiService _api = ApiService();
  bool loading = true;
  List listings = [];

  @override
  void initState() {
    super.initState();
    _loadListings();
  }

  Future<void> _loadListings() async {
    try {
      final res = await _api.getMyListings();
      setState(() {
        listings = res;
        loading = false;
      });
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Failed to load listings: $e")));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Listings"),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: RefreshIndicator(
        onRefresh: _loadListings,
        child: listings.isEmpty
            ? const Center(
                child: Text(
                  "No listings yet.\nAdd a product to get started!",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey),
                ),
              )
            : ListView.builder(
                itemCount: listings.length,
                itemBuilder: (_, i) {
                  final item = listings[i];
                  final product = item['product'] ?? {};
                  final name = product['name'] ?? 'Unnamed Product';
                  final imageUrl =
                      product['imageUrl'] ?? 'https://via.placeholder.com/150';
                  final price = item['price'] ?? 0;
                  final isActive = item['active'] ?? false;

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
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.image_not_supported,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        "₹$price\nStatus: ${isActive ? 'Active' : 'Inactive'}",
                        style: const TextStyle(
                          height: 1.4,
                          color: Colors.black54,
                        ),
                      ),
                      trailing: PopupMenuButton<String>(
                        onSelected: (value) async {
                          if (value == 'deactivate') {
                            await _api.deactivateListing(item['id']);
                          } else if (value == 'delete') {
                            await _api.deleteListing(item['id']);
                          }
                          _loadListings();
                        },
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'deactivate',
                            child: Row(
                              children: const [
                                Icon(Icons.pause, color: Colors.orange),
                                SizedBox(width: 8),
                                Text("Deactivate"),
                              ],
                            ),
                          ),
                          PopupMenuItem(
                            value: 'delete',
                            child: Row(
                              children: const [
                                Icon(Icons.delete, color: Colors.red),
                                SizedBox(width: 8),
                                Text("Delete"),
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
