import 'dart:convert';
import 'package:http/http.dart' as http;

class PaymentService {
  final String baseUrl = 'https://api.campay.net/v1'; // Adjust if different
  final String appUsername = 'your-app-username';
  final String appPassword = 'your-app-password';

  // Basic authentication header creation
  Map<String, String> get _authHeaders => {
        'Content-Type': 'application/json',
        'Authorization':
            'Basic ${base64Encode(utf8.encode('$appUsername:$appPassword'))}',
      };

  /// Request a money transfer (collect payment) from a customer
  /// phoneNumber: Customer's phone with country code e.g. +2376xxxxxxx
  /// amount: amount in FCFA
  /// description: description of payment
  /// externalReference: optional identifier to track payment
  Future<Map<String, dynamic>> initiateTransfer({
    required String phoneNumber,
    required int amount,
    required String description,
    String externalReference = '',
  }) async {
    final url = Uri.parse('$baseUrl/collect');

    final body = jsonEncode({
      'from': phoneNumber,
      'amount': amount.toString(),
      'currency': 'XAF',
      'description': description,
      'external_reference': externalReference,
    });

    final response = await http.post(url, headers: _authHeaders, body: body);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Campay payment initiation failed: ${response.body}');
    }
  }

  /// Query status of a transaction using a reference from previous transfer
  Future<Map<String, dynamic>> getTransactionStatus(String reference) async {
    final url = Uri.parse('$baseUrl/transactions/status');

    final body = jsonEncode({'reference': reference});

    final response = await http.post(url, headers: _authHeaders, body: body);

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to get transaction status: ${response.body}');
    }
  }
}
