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
    final res = await ApiService().getProducts(page: 0, size: 50); // fetch all approved
    setState(() {
      products = res['content'] ?? [];
      loading = false;
    });
  }

  Future<void> createListing() async {
    if (selectedProductId == null || _priceController.text.isEmpty) return;
    await ApiService().createListing(selectedProductId!, double.parse(_priceController.text));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Listing created!")));
    _priceController.clear();
    setState(() => selectedProductId = null);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          DropdownButton<int>(
            hint: const Text("Select Product"),
            value: selectedProductId,
            items: products.map((p) {
              return DropdownMenuItem<int>(
                value: p['id'],
                child: Text(p['name']),
              );
            }).toList(),
            onChanged: (val) => setState(() => selectedProductId = val),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Price",
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 8),
          ElevatedButton(onPressed: createListing, child: const Text("Create Listing")),
        ],
      ),
    );
  }
}
