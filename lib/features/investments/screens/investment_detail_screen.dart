import 'package:flutter/material.dart';
import 'package:makit/core/services/chat_service.dart';
import 'package:makit/features/chat/screens/investment_chat_screen.dart';
import '../models/investment_model.dart';

class InvestmentDetailScreen extends StatelessWidget {
  final Investment investment;
  final String currentUserId;

  const InvestmentDetailScreen({
    super.key,
    required this.investment,
    required this.currentUserId,
  });

  @override
  Widget build(BuildContext context) {
    final chatService = ChatService();

    return Scaffold(
      appBar: AppBar(title: Text(investment.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (investment.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  investment.imageUrl,
                  width: double.infinity,
                  height: 200,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              investment.title,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Amount: \$${investment.amount.toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Return Rate: ${investment.rateOfReturn.toStringAsFixed(2)}%',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Duration: ${investment.durationMonths} months',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            Text(
              investment.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.chat),
                label: const Text('Discuss Investment'),
                onPressed: () async {
                  if (investment.ownerId == currentUserId) {
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("You can't chat with yourself."),
                    ));
                    return;
                  }

                  final participantIds = [currentUserId, investment.ownerId];
                  final chat =
                      await chatService.createOrGetChat(participantIds);

                  if (!context.mounted) return;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => InvestmentChatScreen(
                        chat: chat,
                        currentUserId: currentUserId,
                        investmentName: investment.title,
                      ),
                    ),
                  );
                },
                style:
                    ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/payment',
                    arguments: {
                      'type': 'investment',
                      'id': investment.id,
                      'amount': investment.amount.toInt(),
                      'title': investment.title,
                    },
                  );
                },
                style:
                    ElevatedButton.styleFrom(minimumSize: const Size(200, 48)),
                child: const Text('Invest Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
