// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class KycScreen extends StatefulWidget {
  final String userId;

  const KycScreen({super.key, required this.userId});

  @override
  State<KycScreen> createState() => _KycScreenState();
}

class _KycScreenState extends State<KycScreen> {
  File? _idDocument;
  bool _isUploading = false;
  final _picker = ImagePicker();

  Future<void> _pickIdDocument() async {
    final pickedFile =
        await _picker.pickImage(source: ImageSource.gallery, imageQuality: 75);

    if (pickedFile != null) {
      setState(() {
        _idDocument = File(pickedFile.path);
      });
    }
  }

  Future<String?> _uploadDocument(File file) async {
    await Future.delayed(const Duration(seconds: 2));
    return 'https://mock-storage.com/${widget.userId}-kyc.jpg';
  }

  Future<void> _submitKyc() async {
    if (_idDocument == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an ID document')));
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      final docUrl = await _uploadDocument(_idDocument!);
      
      // Mock update KYC
      await Future.delayed(const Duration(seconds: 1));


      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('KYC submitted successfully')));
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Submission failed: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit KYC'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _idDocument == null
                ? TextButton.icon(
                    onPressed: _pickIdDocument,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Upload ID Document'),
                  )
                : Column(
                    children: [
                      Image.file(_idDocument!, height: 200),
                      TextButton.icon(
                        onPressed: _pickIdDocument,
                        icon: const Icon(Icons.edit),
                        label: const Text('Change Document'),
                      ),
                    ],
                  ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _isUploading ? null : _submitKyc,
              child: _isUploading
                  ? const CircularProgressIndicator()
                  : const Text('Submit KYC'),
            ),
          ],
        ),
      ),
    );
  }
}
