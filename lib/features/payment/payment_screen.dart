import 'package:flutter/material.dart';
import 'payment_service.dart';

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final PaymentService _paymentService = PaymentService();

  final TextEditingController _phoneController = TextEditingController();
  late final TextEditingController _amountController = TextEditingController();

  bool _isLoading = false;
  String? _statusMessage;

  late String paymentType;
  late String paymentTitle;
  late int paymentAmount;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>?;

    if (args != null) {
      paymentType = args['type'] ?? 'unknown';
      paymentTitle = args['title'] ?? '';
      paymentAmount = args['amount'] ?? 0;
      _amountController.text = paymentAmount.toString();
    } else {
      paymentType = 'unknown';
      paymentTitle = '';
      paymentAmount = 0;
      _amountController.text = '';
    }
  }

  Future<void> _startPayment() async {
    final phone = _phoneController.text.trim();
    final amountText = _amountController.text.trim();

    if (phone.isEmpty || amountText.isEmpty) {
      setState(() {
        _statusMessage = 'Please enter phone number and amount.';
      });
      return;
    }

    final amount = int.tryParse(amountText);
    if (amount == null || amount <= 0) {
      setState(() {
        _statusMessage = 'Please enter a valid amount.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _statusMessage = null;
    });

    try {
      final description = '$paymentType payment for $paymentTitle';
      final result = await _paymentService.initiateTransfer(
        phoneNumber: phone,
        amount: amount,
        description: description,
        externalReference:
            '${paymentType}_${DateTime.now().millisecondsSinceEpoch}',
      );

      if (result['status'] == 'SUCCESSFUL') {
        setState(() {
          _statusMessage = 'Payment successful!';
        });
      } else {
        setState(() {
          _statusMessage = 'Pending or failed: ${result['message'] ?? result}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage = 'Error: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pay for $paymentTitle')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _phoneController,
              decoration: const InputDecoration(
                  labelText: 'Phone Number (e.g. +2376xxxxxxx)'),
              keyboardType: TextInputType.phone,
            ),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount (FCFA)'),
              keyboardType: TextInputType.number,
              enabled: false, // disable editing amount since passed as argument
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _startPayment, child: const Text('Pay')),
            if (_statusMessage != null) ...[
              const SizedBox(height: 20),
              Text(
                _statusMessage!,
                style: const TextStyle(color: Colors.red),
              )
            ]
          ],
        ),
      ),
    );
  }
}
