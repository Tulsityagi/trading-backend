import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';

class AddListingScreen extends StatefulWidget {
  const AddListingScreen({super.key});

  @override
  State<AddListingScreen> createState() => _AddListingScreenState();
}

class _AddListingScreenState extends State<AddListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController priceCtrl = TextEditingController();
  final TextEditingController imageCtrl = TextEditingController();

  final ApiService _api = ApiService();
  bool _loading = false;
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();

  @override
  void dispose() {
    nameCtrl.dispose();
    descCtrl.dispose();
    priceCtrl.dispose();
    imageCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _selectedImage = File(picked.path);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      final double price = double.tryParse(priceCtrl.text.trim()) ?? 0.0;
      if (price <= 0) throw Exception("Price must be greater than 0");

      // ✅ Seller adding product for admin approval
      await _api.createSellerProduct(
        name: nameCtrl.text.trim(),
        description: descCtrl.text.trim(),
        price: price,
        imageUrl: imageCtrl.text.trim().isEmpty
            ? "https://via.placeholder.com/150"
            : imageCtrl.text.trim(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Product submitted for admin approval")),
      );

      // Clear form
      nameCtrl.clear();
      descCtrl.clear();
      priceCtrl.clear();
      imageCtrl.clear();
      setState(() => _selectedImage = null);

      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("❌ Error adding listing: $e")));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Product for Approval"),
        backgroundColor: Colors.deepPurple.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Product Name
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Product Name",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Enter product name" : null,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(
                  labelText: "Description",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? "Enter description" : null,
              ),
              const SizedBox(height: 16),

              // Price
              TextFormField(
                controller: priceCtrl,
                decoration: const InputDecoration(
                  labelText: "Price (₹)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) {
                    return "Enter product price";
                  }
                  final double? p = double.tryParse(v.trim());
                  if (p == null || p <= 0) return "Enter valid price";
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Image URL (optional)
              TextFormField(
                controller: imageCtrl,
                decoration: const InputDecoration(
                  labelText: "Image URL (optional)",
                  hintText: "https://example.com/image.jpg",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),

              // Image Picker (optional - preview only)
              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo),
                label: const Text("Choose Image from Gallery (optional)"),
              ),
              if (_selectedImage != null) ...[
                const SizedBox(height: 10),
                Image.file(
                  _selectedImage!,
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ],
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                height: 50,
                child: ElevatedButton.icon(
                  icon: _loading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.add_box_outlined),
                  label: Text(
                    _loading ? "Submitting..." : "Submit for Approval",
                    style: const TextStyle(fontSize: 16),
                  ),
                  onPressed: _loading ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
