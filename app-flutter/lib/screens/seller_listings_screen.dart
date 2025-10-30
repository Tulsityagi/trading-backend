import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SellerListingsScreen extends StatefulWidget {
  const SellerListingsScreen({super.key});

  @override
  State<SellerListingsScreen> createState() => _SellerListingsScreenState();
}

class _SellerListingsScreenState extends State<SellerListingsScreen> {
  List<dynamic> listings = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchListings();
  }

  Future<void> fetchListings() async {
    setState(() => loading = true);
    listings = await ApiService().getMyListings();
    setState(() => loading = false);
  }

  Future<void> deactivateListing(int id) async {
    await ApiService().deactivateListing(id);
    fetchListings();
  }

  Future<void> deleteListing(int id) async {
    await ApiService().deleteListing(id);
    fetchListings();
  }

  Future<void> editPrice(int id, double price) async {
    await ApiService().createListing(id, price); // backend currently updates via same endpoint
    fetchListings();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) return const Center(child: CircularProgressIndicator());

    return listings.isEmpty
        ? const Center(child: Text("No listings available"))
        : ListView.builder(
      itemCount: listings.length,
      itemBuilder: (context, index) {
        final listing = listings[index];
        final TextEditingController priceController =
        TextEditingController(text: listing['price'].toString());
        return Card(
          margin: const EdgeInsets.all(8),
          child: ListTile(
            title: Text(listing['product']['name']),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Active: ${listing['active']}"),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Price"),
                  onSubmitted: (value) {
                    final newPrice = double.tryParse(value);
                    if (newPrice != null) editPrice(listing['id'], newPrice);
                  },
                ),
              ],
            ),
            trailing: Column(
              children: [
                IconButton(
                    icon: const Icon(Icons.cancel),
                    onPressed: () => deactivateListing(listing['id'])),
                IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => deleteListing(listing['id'])),
              ],
            ),
          ),
        );
      },
    );
  }
}
