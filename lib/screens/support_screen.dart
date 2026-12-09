import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:swiftly_service/theme/theme_provider.dart';
import 'package:swiftly_service/widgets/custom_scaffold.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // For web detection only

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  // Function to launch email or phone with enhanced error handling
  Future<void> _launchURL(String url, BuildContext context) async {
    try {
      String platformInfo = kIsWeb ? 'web' : 'mobile'; // Simplified platform check
      print('Attempting to launch URL: $url on $platformInfo');
      if (await canLaunch(url)) {
        bool launched = await launch(url, forceSafariVC: false, forceWebView: false);
        if (launched) {
          print('Successfully launched URL: $url');
        } else {
          print('Launch returned false for URL: $url');
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to launch the app. Please ensure a default app is installed.')),
            );
          }
        }
      } else {
        print('Cannot launch URL: $url (canLaunch returned false)');
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No app available to handle this action. Install an email or phone app.')),
          );
        }
      }
    } catch (e) {
      print('Error launching URL: $url - Exception: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching: $e. Contact support if needed.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return CustomScaffold(
      appBarTitle: 'Support',
      showAppBar: true,
      useImageBackground: false,
      child: Builder(
        builder: (context) => Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Support Icon Placeholder with Animation
                  Center(
                    child: FadeInDown(
                      duration: const Duration(milliseconds: 800),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.support_agent,
                          size: 50,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Title with Animation
                  FadeInUp(
                    duration: const Duration(milliseconds: 600),
                    child: Text(
                      'Customer Support',
                      style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                        color: Theme.of(context).colorScheme.onBackground,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Contact Information
                  FadeInUp(
                    duration: const Duration(milliseconds: 700),
                    child: Text(
                      'We’re here to help you with any issues or questions. Reach out to us anytime!',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.8),
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FadeInUp(
                    duration: const Duration(milliseconds: 800),
                    child: Row(
                      children: [
                        Icon(Icons.email, color: Theme.of(context).colorScheme.primary, size: 20),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _launchURL('mailto:support@swiftlyservice.com?subject=Support%20Request', context),
                          child: Text(
                            'support@swiftlyservice.com',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,

                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInUp(
                    duration: const Duration(milliseconds: 900),
                    child: Row(
                      children: [
                        Icon(Icons.phone, color: Theme.of(context).colorScheme.primary, size: 20),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _launchURL('tel:+18007593835', context),
                          child: Text(
                            '18007593835',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.primary,
                              fontSize: 16,

                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInUp(
                    duration: const Duration(milliseconds: 1000),
                    child: Text(
                      'Support Hours: Monday - Friday, 9 AM - 6 PM IST',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onBackground.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // FAQ Section
                  FadeInUp(
                    duration: const Duration(milliseconds: 1100),
                    child: Text(
                      'Frequently Asked Questions',
                      style: Theme.of(context).textTheme.titleLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onBackground,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInUp(
                    duration: const Duration(milliseconds: 1200),
                    child: _buildFAQItem(context, 'How do I receive payments?',
                        'Payments are processed weekly and deposited to your linked bank account after a 3-day holding period.'),
                  ),
                  FadeInUp(
                    duration: const Duration(milliseconds: 1300),
                    child: _buildFAQItem(context, 'What are the service fees?',
                        'Swiftly Service charges a 10% fee on each transaction, deducted before payment is released.'),
                  ),
                  FadeInUp(
                    duration: const Duration(milliseconds: 1400),
                    child: _buildFAQItem(context, 'How do I update my payment details?',
                        'Go to the Settings screen, select Payment Info, and update your bank account or payment method.'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(BuildContext context, String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onBackground,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            answer,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onBackground.withOpacity(0.8),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}