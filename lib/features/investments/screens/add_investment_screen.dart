import 'package:flutter/material.dart';
import '../models/investment_model.dart';
import 'package:makit/core/services/investment_service.dart';

class AddInvestmentScreen extends StatefulWidget {
  final String farmerId; // To link investment with farmer

  const AddInvestmentScreen({super.key, required this.farmerId});

  @override
  State<AddInvestmentScreen> createState() => _AddInvestmentScreenState();
}

class _AddInvestmentScreenState extends State<AddInvestmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final InvestmentService _investmentService = InvestmentService();

  String title = '';
  String description = '';
  double amount = 0;
  double rateOfReturn = 0;
  int durationMonths = 0;
  String imageUrl = '';

  bool isSaving = false;

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() {
      isSaving = true;
    });

    try {
      final investment = Investment(
        id: '',
        ownerId:
            widget.farmerId, // Corrected: use 'ownerId' instead of 'farmerId'
        title: title,
        description: description,
        amount: amount,
        rateOfReturn: rateOfReturn,
        durationMonths: durationMonths,
        imageUrl: imageUrl,
      );

      await _investmentService.addInvestment(investment);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Investment successfully added')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to add investment: $e')),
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
      appBar: AppBar(title: const Text('Add Investment')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Title'),
                onSaved: (val) => title = val!.trim(),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter a title' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 3,
                onSaved: (val) => description = val!.trim(),
                validator: (val) =>
                    val == null || val.isEmpty ? 'Enter a description' : null,
              ),
              TextFormField(
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onSaved: (val) => amount = double.tryParse(val ?? '') ?? 0,
                validator: (val) {
                  final v = double.tryParse(val ?? '');
                  if (v == null || v <= 0) return 'Enter a valid amount';
                  return null;
                },
              ),
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Rate of Return (%)'),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onSaved: (val) =>
                    rateOfReturn = double.tryParse(val ?? '') ?? 0,
                validator: (val) {
                  final v = double.tryParse(val ?? '');
                  if (v == null || v <= 0) return 'Enter a valid return rate';
                  return null;
                },
              ),
              TextFormField(
                decoration:
                    const InputDecoration(labelText: 'Duration (Months)'),
                keyboardType: TextInputType.number,
                onSaved: (val) => durationMonths = int.tryParse(val ?? '') ?? 0,
                validator: (val) {
                  final v = int.tryParse(val ?? '');
                  if (v == null || v <= 0) return 'Enter a valid duration';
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
                    : const Text('Add Investment'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
