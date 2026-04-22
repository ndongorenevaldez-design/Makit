import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/investment_model.dart';
import 'investment_detail_screen.dart';

class InvestmentsScreen extends StatefulWidget {
  final String currentUserId;

  const InvestmentsScreen({super.key, required this.currentUserId});

  @override
  State<InvestmentsScreen> createState() => _InvestmentsScreenState();
}

class _InvestmentsScreenState extends State<InvestmentsScreen> {
  List<Investment> investments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchInvestments();
  }

  Future<void> fetchInvestments() async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance.collection('investments').get();

      final allInvestments = querySnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id; // include document ID
        return Investment.fromMap(data);
      }).toList();

      setState(() {
        investments = allInvestments;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      // Optionally handle error (show snackbar, logging, etc.)
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Investments')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: investments.length,
              itemBuilder: (context, index) {
                final investment = investments[index];
                return ListTile(
                  leading: investment.imageUrl.isNotEmpty
                      ? Image.network(
                          investment.imageUrl,
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                        )
                      : const Icon(Icons.attach_money),
                  title: Text(investment.title),
                  subtitle: Text(
                      'Return: ${investment.rateOfReturn.toStringAsFixed(2)}%, Duration: ${investment.durationMonths} months'),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => InvestmentDetailScreen(
                          investment: investment,
                          currentUserId: widget.currentUserId, // pass here
                        ),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
