import 'package:flutter/material.dart';
import '../services/api_service.dart';

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({super.key});

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  List<dynamic> products = [];
  bool loading = true;
  int? selectedProductId;
  final TextEditingController _priceController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    setState(() => loading = true);
    final res = await ApiService().getProducts(page: 0, size: 50);
    setState(() {
      products = res['content'] ?? [];
      loading = false;
    });
  }

  Future<void> createListing() async {
    if (selectedProductId == null || _priceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Select a product and enter price")),
      );
      return;
    }

    await ApiService().createListingForProduct(
      selectedProductId!,
      double.parse(_priceController.text),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Listing created successfully!")),
    );

    _priceController.clear();
    setState(() => selectedProductId = null);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Product to List"),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButtonFormField<int>(
              decoration: const InputDecoration(
                labelText: "Select Product",
                border: OutlineInputBorder(),
              ),
              initialValue: selectedProductId,
              items: products.map((p) {
                return DropdownMenuItem<int>(
                  value: p['id'],
                  child: Text(p['name']),
                );
              }).toList(),
              onChanged: (val) => setState(() => selectedProductId = val),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Price",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: createListing,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text(
                  "Create Listing",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
