import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProductDetailScreen extends StatefulWidget {
  final Map
  product; // expects a Product object with fields: id, name, imageUrl, description, price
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
      // API expects product or listing ID
      await api.placeOrder(widget.product['id'], quantity);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order placed successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Failed to place order: $e")));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;

    return Scaffold(
      appBar: AppBar(title: Text(p['name'] ?? 'Product Details')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (p['imageUrl'] != null && p['imageUrl'].isNotEmpty)
              Image.network(p['imageUrl'], height: 200),
            const SizedBox(height: 16),
            Text(p['description'] ?? '', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 16),
            Text(
              'Price: ₹${p['price']}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 16),
            TextField(
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Quantity",
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                setState(() {
                  quantity = int.tryParse(val) ?? 1;
                });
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
