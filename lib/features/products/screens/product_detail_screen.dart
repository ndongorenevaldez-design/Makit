import 'package:flutter/material.dart';
import 'package:makit/features/products/models/product_model.dart';
import 'package:makit/core/services/chat_service.dart';
import 'package:makit/features/chat/screens/product_chat_screen.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;
  final String currentUserId;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final chatService = ChatService();

    return Scaffold(
      appBar: AppBar(title: Text(product.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (product.imageUrl.isNotEmpty)
              Image.network(product.imageUrl, fit: BoxFit.cover),
            const SizedBox(height: 16),
            Text(
              product.name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              '\$${product.price.toStringAsFixed(2)}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(color: Colors.green),
            ),
            const SizedBox(height: 16),
            Text(
              product.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.chat),
              label: const Text('Chat with Seller'),
              onPressed: () async {
                if (product.ownerId == currentUserId) {
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("You can't chat with yourself")),
                  );
                  return;
                }

                final participantIds = [currentUserId, product.ownerId];
                final chat = await chatService.createOrGetChat(participantIds);

                if (!context.mounted) return;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductChatScreen(
                      chat: chat,
                      currentUserId: currentUserId,
                      productName: product.name,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/payment',
                    arguments: {
                      'type': 'product',
                      'id': product.id,
                      'amount': product.price.toInt(),
                      'title': product.name,
                    },
                  );
                },
                style:
                    ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
                child: const Text('Buy Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
