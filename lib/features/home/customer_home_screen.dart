import 'dart:math';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/services/profile_service.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({super.key});

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  final ProfileService _profileService = ProfileService();

  List<Map<String, dynamic>> _farmerProducts = [];
  bool _loadingProducts = true;

  @override
  void initState() {
    super.initState();
    _fetchFarmerProducts();
  }

  Future<void> _fetchFarmerProducts() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('farmer_products')
          .limit(20) // fetch up to 20 products
          .get();
      final allProducts = querySnapshot.docs.map((doc) => doc.data()).toList();

      allProducts.shuffle(Random());
      setState(() {
        _farmerProducts =
            allProducts.take(5).toList(); // show 5 random products
        _loadingProducts = false;
      });
    } catch (e) {
      setState(() {
        _loadingProducts = false;
      });
      // handle error or show a message if needed
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Investments & Products')),
      body: Column(
        children: [
          Expanded(
            flex: 2,
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _profileService.getActiveInvestments(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No active investments.'));
                }
                final investments = snapshot.data!.docs;
                return ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: investments.length,
                  itemBuilder: (context, index) {
                    final invest = investments[index].data();
                    return Card(
                      margin: const EdgeInsets.all(8),
                      child: Container(
                        width: 200,
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(invest['name'] ?? 'Unknown'),
                            Text(
                                'Return: ${invest['returnPercent'] ?? 'N/A'}%'),
                            Text('\$${invest['amountRequired'] ?? 'N/A'}'),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              'Farmer Products',
              style: Theme.of(context).textTheme.titleLarge, // fixed here
            ),
          ),
          Expanded(
            flex: 3,
            child: _loadingProducts
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    itemCount: _farmerProducts.length,
                    itemBuilder: (context, index) {
                      final product = _farmerProducts[index];
                      return ListTile(
                        leading: product['imageUrl'] != null
                            ? Image.network(product['imageUrl'],
                                width: 50, height: 50, fit: BoxFit.cover)
                            : const Icon(Icons.agriculture),
                        title: Text(product['name'] ?? 'Product'),
                        subtitle: Text(product['description'] ?? ''),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
