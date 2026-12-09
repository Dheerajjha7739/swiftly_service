import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animate_do/animate_do.dart';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swiftly_service/screens/pending_approval_screen.dart';
import 'package:swiftly_service/screens/upload_provider.dart';
import 'package:swiftly_service/widgets/custom_scaffold.dart';

class DocumentUploadScreen extends StatefulWidget {
  final String serviceType;
  const DocumentUploadScreen({super.key, required this.serviceType});

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  @override
  Widget build(BuildContext context) {
    return Consumer<UploadProvider>(
      builder: (context, uploadProvider, child) {
        return CustomScaffold(
          showAppBar: false,
          useImageBackground: false,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.blue.shade300, Colors.orange.shade200],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeInDown(
                        child: Text(
                          'Upload Your Documents',
                          style: Theme.of(context)
                              .textTheme
                              .headlineMedium!
                              .copyWith(color: Colors.white),
                        ),
                      ),
                      const SizedBox(height: 20),
                      _buildUploadCard('ID Proof', 'idProof', uploadProvider),
                      if (widget.serviceType == 'Driver' || widget.serviceType == 'Security Guard')
                        _buildUploadCard('License', 'license', uploadProvider),
                      if (widget.serviceType == 'Plumber' || widget.serviceType == 'Electrician')
                        _buildUploadCard('Certificate', 'certificate', uploadProvider),
                      const SizedBox(height: 30),
                      uploadProvider.isLoading
                          ? const Center(child: CircularProgressIndicator(color: Colors.white))
                          : ZoomIn(
                        child: SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () => _submitDocuments(uploadProvider),
                            child: const Text('Submit Documents'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildUploadCard(String title, String type, UploadProvider provider) {
    final file = provider.documents[type];
    return FadeInUp(
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.only(bottom: 10),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              ElevatedButton.icon(
                onPressed: () => _pickFile(type, provider),
                icon: const Icon(Icons.upload_file),
                label: Text('Upload $title'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade100,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
              ),
              if (file != null) ...[
                const SizedBox(height: 10),
                _buildPreview(file),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(File file) {
    final isImage = ['jpg', 'jpeg', 'png'].contains(file.path.split('.').last.toLowerCase());
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: isImage
          ? Image.file(file, height: 100, width: 100, fit: BoxFit.cover)
          : const Icon(Icons.picture_as_pdf, size: 60, color: Colors.red),
    );
  }

  Future<void> _pickFile(String type, UploadProvider provider) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'pdf'],
    );
    if (result != null && result.files.single.path != null) {
      provider.setDocument(type, File(result.files.single.path!));
    }
  }

  Future<void> _submitDocuments(UploadProvider provider) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User not logged in.')),
      );
      return;
    }

    if (provider.documents['idProof'] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID Proof is required.')),
      );
      return;
    }

    provider.setLoading(true);
    try {
      final providerId = user.uid;
      final documents = <String, String>{};

      final idProofUrl = await _uploadFile(provider.documents['idProof']!, providerId, 'idProof');
      if (idProofUrl != null) documents['idProof'] = idProofUrl;

      if (provider.documents['license'] != null) {
        final licenseUrl = await _uploadFile(provider.documents['license']!, providerId, 'license');
        if (licenseUrl != null) documents['license'] = licenseUrl;
      }

      if (provider.documents['certificate'] != null) {
        final certUrl =
        await _uploadFile(provider.documents['certificate']!, providerId, 'certificate');
        if (certUrl != null) documents['certificate'] = certUrl;
      }

      await FirebaseFirestore.instance.collection('users').doc(providerId).set({
        'documents': documents,
        'status': 'pending',
      }, SetOptions(merge: true));

      provider.clearDocuments();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const PendingApprovalScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Submission failed: $e')),
      );
    } finally {
      provider.setLoading(false);
    }
  }

  Future<String?> _uploadFile(File file, String providerId, String type) async {
    try {
      final ref = FirebaseStorage.instance
          .ref()
          .child('service_provider_documents/$providerId/$type.${file.path.split('.').last}');
      await ref.putFile(file);
      return await ref.getDownloadURL();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed for $type: $e')),
      );
      return null;
    }
  }
}