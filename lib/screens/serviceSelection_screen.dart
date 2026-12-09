import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import 'package:swiftly_service/screens/documentupload_screen.dart';
import 'package:swiftly_service/widgets/custom_scaffold.dart';
import 'package:swiftly_service/theme/theme.dart';

class ServiceSelectionScreen extends StatefulWidget {
  const ServiceSelectionScreen({super.key});

  @override
  State<ServiceSelectionScreen> createState() => _ServiceSelectionScreenState();
}

class _ServiceSelectionScreenState extends State<ServiceSelectionScreen> {
  String? _selectedService;
  bool _isLoading = false;

  final List<Map<String, dynamic>> _services = [
    {'title': 'Maids/Cooks', 'icon': Icons.person, 'iconColor': Colors.orange},
    {'title': 'Driver', 'icon': Icons.drive_eta, 'iconColor': Colors.blue},
    {'title': 'Security Guard', 'icon': Icons.security, 'iconColor': Colors.black},
    {'title': 'Plumber', 'icon': Icons.plumbing, 'iconColor': Colors.green},
    {'title': 'Electrician', 'icon': Icons.lightbulb, 'iconColor': Colors.yellow},
    {'title': 'Dog Walker', 'icon': Icons.pets, 'iconColor': Colors.brown},
  ];

  Future<void> _saveServiceSelection() async {
    if (_selectedService == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a service type')),
        );
      }
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('User not authenticated');
      }
      final providerId = user.uid;

      // Check if the document exists and serviceType is already set
      final doc = await FirebaseFirestore.instance.collection('users').doc(providerId).get();
      final docData = doc.data();

      if (doc.exists && docData != null && docData.containsKey('serviceType') && docData['serviceType'] != null) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Service type already set. Edit from Home or Profile screen.')),
          );
          setState(() => _isLoading = false);
        }
        return;
      }

      // Update the serviceType field in Firestore
      await FirebaseFirestore.instance.collection('users').doc(providerId).set(
        {'serviceType': _selectedService},
        SetOptions(merge: true),
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service type saved successfully')),
        );
        await Future.delayed(const Duration(seconds: 1));
        if (context.mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DocumentUploadScreen(serviceType: _selectedService!),
            ),
          );
        }
      }
    } on FirebaseException catch (e) {
      if (context.mounted) {
        if (e.code == 'permission-denied') {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Permission denied. Please check your account permissions.')),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Firestore error: ${e.message}')),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (context.mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      showAppBar: true,
      appBarTitle: 'Select Service',
      useImageBackground: false,
      child: Column(
        children: [
          const Expanded(flex: 0, child: SizedBox(height:0)),
          Expanded(
            flex: 7,
            child: Container(
              padding: const EdgeInsets.fromLTRB(25.0, 50.0, 25.0, 20.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(40.0),
                  topRight: Radius.circular(40.0),
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeInDown(
                      duration: const Duration(milliseconds: 500),
                      child: Text(
                        'Choose Your Service',
                        style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                          color: lightColorScheme.primary,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(), // Fixed typo here
                      crossAxisCount: 2,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                      children: _services.map((service) {
                        final isSelected = _selectedService == service['title'];
                        return FadeInUp(
                          duration: const Duration(milliseconds: 600),
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedService = service['title']),
                            child: Card(
                              elevation: isSelected ? 8 : 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                                side: BorderSide(
                                  color: isSelected ? lightColorScheme.primary : Colors.grey.withOpacity(0.2),
                                ),
                              ),
                              child: Container(
                                decoration: BoxDecoration(
                                  gradient: isSelected
                                      ? LinearGradient(
                                    colors: [
                                      lightColorScheme.primary.withOpacity(0.1),
                                      lightColorScheme.secondary.withOpacity(0.1)
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                      : null,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      service['icon'],
                                      size: 40,
                                      color: isSelected ? lightColorScheme.primary : service['iconColor'],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      service['title'],
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                        color: isSelected ? lightColorScheme.primary : Colors.black,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 40),
                    _isLoading
                        ? const Center(
                      child: CircularProgressIndicator(
                        color: Colors.white,
                      ),
                    )
                        : ZoomIn(
                      duration: const Duration(milliseconds: 700),
                      child: SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _saveServiceSelection,
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                          ).copyWith(
                            backgroundColor: MaterialStateProperty.all(Colors.transparent),
                            foregroundColor: MaterialStateProperty.all(Colors.white),
                            overlayColor: MaterialStateProperty.all(Colors.white.withOpacity(0.1)),
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [lightColorScheme.primary, lightColorScheme.secondary],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Center(
                              child: Text(
                                'Next',
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}