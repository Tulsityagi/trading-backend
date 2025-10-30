import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map product; // expects a SellerListing, not just Product
  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final ApiService api = ApiService();
  int quantity = 1;
  bool loading = false;

  Future<void> placeOrder() async {
    setState(() => loading = true);
    try {
      // sellerListingId comes from the listing, not the base product
      await api.placeOrder(widget.product['id'], quantity);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order placed successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to place order: $e")),
      );
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final listing = widget.product;

    return Scaffold(
      appBar: AppBar(title: Text(listing['product']['name'])),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (listing['product']['imageUrl'] != null)
              Image.network(listing['product']['imageUrl'], height: 200),
            const SizedBox(height: 16),
            Text(listing['product']['description'] ?? '', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text('Price: ₹${listing['price']}', style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                quantity = int.tryParse(val) ?? 1;
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : placeOrder,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text("Place Order"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
