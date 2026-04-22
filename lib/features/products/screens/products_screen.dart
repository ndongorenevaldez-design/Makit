import 'package:flutter/material.dart';
import 'package:makit/features/products/models/product_model.dart';
import 'package:makit/core/services/product_service.dart';
import 'product_detail_screen.dart';

class ProductsScreen extends StatelessWidget {
  final String? ownerId; // renamed from farmerId
  final String currentUserId;

  const ProductsScreen({super.key, this.ownerId, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final productService = ProductService();

    return Scaffold(
      appBar: AppBar(title: const Text('Products')),
      body: StreamBuilder<List<Product>>(
        stream: productService.getProducts(ownerId: ownerId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text('No products found'));
          }
          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return ListTile(
                leading: product.imageUrl.isNotEmpty
                    ? Image.network(product.imageUrl,
                        width: 50, height: 50, fit: BoxFit.cover)
                    : const Icon(Icons.shopping_bag),
                title: Text(product.name),
                subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(
                        product: product,
                        currentUserId: currentUserId,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: ownerId == null
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.pushNamed(context, '/add-product',
                    arguments: ownerId);
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}
