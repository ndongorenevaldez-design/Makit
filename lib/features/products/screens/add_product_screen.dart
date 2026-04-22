import 'package:flutter/material.dart';
import 'package:makit/features/products/models/product_model.dart';
import 'package:makit/core/services/product_service.dart';

class AddProductScreen extends StatefulWidget {
  final String ownerId; // Changed from farmerId for owner linkage

  const AddProductScreen({super.key, required this.ownerId});

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProductService _productService = ProductService();

  String name = '';
  String description = '';
  double price = 0;
  String imageUrl = '';

  bool isSaving = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      isSaving = true;
    });

    try {
      final product = Product(
        id: '',
        ownerId: widget.ownerId, // Use ownerId
        name: name,
        description: description,
        price: price,
        imageUrl: imageUrl,
      );

      await _productService.addProduct(product);

      if (!mounted) return; // Guard for async context usage

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Product successfully added')),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add product: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Product')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
                onSaved: (val) => name = val!.trim(),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter a name' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                onSaved: (val) => description = val!.trim(),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter a description' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onSaved: (val) => price = double.tryParse(val ?? '') ?? 0,
                validator: (val) {
                  final v = double.tryParse(val ?? '');
                  if (v == null || v <= 0) return 'Enter a valid price';
                  return null;
                },
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Image URL'),
                onSaved: (val) => imageUrl = val!.trim(),
                validator: (val) {
                  if (val == null) return null;
                  if (val.isNotEmpty && !Uri.tryParse(val)!.isAbsolute) {
                    return 'Enter a valid URL';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isSaving ? null : _submit,
                child: isSaving
                    ? const CircularProgressIndicator()
                    : const Text('Add Product'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
