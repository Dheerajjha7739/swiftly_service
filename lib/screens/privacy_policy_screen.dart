import 'package:flutter/material.dart';
import 'package:swiftly_service/theme/theme_provider.dart';
import 'package:swiftly_service/widgets/custom_scaffold.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final DateTime now = DateTime.now();
    return CustomScaffold(
      showAppBar: true,
      appBarTitle: 'Privacy Policy',
      useImageBackground: false,
      child: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.background,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Privacy Policy',
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Last Updated: ${now.toIso8601String().split('T')[0]}',
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    '''
At Swiftly Service, we are committed to protecting your privacy. This Privacy Policy explains how we collect, use, disclose, and safeguard your information when you use our mobile application and services.

### 1. Information We Collect
We may collect the following types of information:
- **Personal Information**: Name, email address, phone number, and location provided during registration.
- **Profile Image**: Optional image uploaded by you for your profile.
- **Usage Data**: Information on how you interact with our app (e.g., booking history).

### 2. How We Use Your Information
We use your information to:
- Provide and maintain our services.
- Process transactions and send notifications.
- Improve our app based on user feedback and analytics.

### 3. How We Share Your Information
We do not sell your personal information. We may share it with:
- Service providers to assist with app functionality.
- Legal authorities if required by law.

### 4. Security
We implement reasonable security measures to protect your data, but no online transmission is fully secure.

### 5. Your Rights
You have the right to:
- Access, update, or delete your personal information.
- Request data portability or restrict processing.

### 6. Changes to This Policy
We may update this Privacy Policy periodically. We will notify you of significant changes via the app or email.

### Contact Us
If you have questions, contact us at support@swiftlyservice.com.

This is a sample policy. Replace it with your actual privacy policy text as required by law.
                    ''',
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}