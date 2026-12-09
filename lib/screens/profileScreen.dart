import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:swiftly_service/screens/edit_profile_screen.dart';
import 'package:swiftly_service/screens/about_screen.dart';
import 'package:swiftly_service/screens/support_screen.dart';
import 'package:swiftly_service/screens/privacy_policy_screen.dart';
import 'package:swiftly_service/screens/delete_account_screen.dart';
import 'package:swiftly_service/screens/settings_screen.dart';
import 'package:swiftly_service/screens/welcome_screen.dart';
import 'package:swiftly_service/theme/theme.dart';
import 'package:swiftly_service/widgets/custom_scaffold.dart';
import 'package:swiftly_service/screens/image_upload_service.dart';
import 'package:permission_handler/permission_handler.dart'; // Added for permissions

class ProfileScreen extends StatefulWidget {
  final String userId;
  const ProfileScreen({super.key, required this.userId});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ImagePicker _picker = ImagePicker();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isUploading = false;
  String? _imageUrl; // Local state for image URL

  late Future<DocumentSnapshot> userDataFuture;

  @override
  void initState() {
    super.initState();
    userDataFuture = _loadUserData();
    _loadUserData().then((doc) {
      if (doc.exists) {
        setState(() {
          _imageUrl = doc['profileImageUrl'] as String?;
        });
        print('Updated _imageUrl: $_imageUrl');
      }
    });
  }

  Future<DocumentSnapshot> _loadUserData() async {
    return FirebaseFirestore.instance
        .collection('users') // Changed back to 'users' to match your Firestore collection
        .doc(widget.userId)
        .get();
  }

  Future<void> _pickImage() async {
    if (_isUploading) return;
    setState(() => _isUploading = true);

    // Show loading dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    // Request photo/gallery permission
    final permissionStatus = await Permission.photos.request();
    print('Permission status: $permissionStatus'); // Debug log
    if (permissionStatus.isDenied || permissionStatus.isPermanentlyDenied) {
      if (context.mounted) {
        Navigator.pop(context); // Close dialog
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Photo gallery permission required. Please enable it in settings.'),
            action: SnackBarAction(
              label: 'Settings',
              onPressed: () async {
                await openAppSettings();
              },
            ),
          ),
        );
      }
      setState(() => _isUploading = false);
      return;
    }

    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    print('Picked file: $pickedFile'); // Debug log
    if (pickedFile != null && context.mounted) {
      try {
        await ImageUploadService.uploadImage(File(pickedFile.path), context);
        // Refresh data after upload
        final doc = await _loadUserData();
        if (doc.exists) {
          setState(() {
            _imageUrl = doc['profileImageUrl'] as String?;
          });
        }
        if (context.mounted) {
          Navigator.pop(context); // Close dialog
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile image uploaded successfully!')),
          );
        }
      } catch (e) {
        print('Image upload error: $e');
        if (context.mounted) {
          Navigator.pop(context); // Close dialog
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to upload image: $e')),
          );
        }
      }
    } else {
      if (context.mounted) {
        Navigator.pop(context); // Close dialog if no file picked or error
        print('No file picked or picker failed'); // Debug log
      }
    }
    if (context.mounted) setState(() => _isUploading = false);
  }

  Future<void> _logout() async {
    bool? confirmLogout = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Logout'),
          content: const Text('Are you sure you want to log out?'),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('No', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text('Yes', style: TextStyle(color: lightColorScheme.primary)),
            ),
          ],
        );
      },
    );

    if (confirmLogout == true) {
      await _auth.signOut();
      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const WelcomeScreen()),
        );
      }
    }
  }

  ImageProvider _getProfileImage(String path) {
    try {
      return AssetImage(path);
    } catch (e) {
      return const AssetImage('assets/images/default_profile.jpg');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomScaffold(
      showAppBar: false,
      useImageBackground: false,
      child: FutureBuilder<DocumentSnapshot>(
        future: userDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    'Loading...',
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                  ),
                ],
              ),
            );
          }
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, color: Colors.red, size: 40),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading profile: ${snapshot.error}',
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.person_off, color: Colors.grey, size: 40),
                  const SizedBox(height: 16),
                  Text(
                    'No profile data found',
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final data = snapshot.data!.data() as Map<String, dynamic>;
          final name = data['name'] ?? 'User';
          final email = _auth.currentUser?.email ?? data['email'] ?? 'No email';
          final phone = data['phone'] ?? 'Not set';
          final imageUrl = data['profileImageUrl'] ?? '';
          final status = data['status'] ?? 'Not set';

          return SingleChildScrollView(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        margin: const EdgeInsets.only(top: 20),
                        width: 120,
                        child: CircleAvatar(
                          radius: 60,
                          backgroundImage: _imageUrl != null && _imageUrl!.isNotEmpty
                              ? NetworkImage('$_imageUrl?${DateTime.now().millisecondsSinceEpoch}') as ImageProvider
                              : _getProfileImage('assets/images/profile.jpg'),
                          backgroundColor: Colors.grey[300],
                          onBackgroundImageError: (_, __) =>
                          const Icon(Icons.person, size: 120, color: Colors.grey),
                        ),
                      ),
                      if (!_isUploading)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: IconButton(
                            icon: const Icon(Icons.camera_alt, color: Colors.white),
                            onPressed: _pickImage,
                            style: IconButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.primary,
                              shape: const CircleBorder(),
                              padding: const EdgeInsets.all(8),
                            ),
                          ),
                        ),
                      if (_isUploading)
                        const Positioned(
                          bottom: 0,
                          right: 0,
                          child: CircularProgressIndicator(),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    email,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    phone,
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: Theme.of(context).colorScheme.onBackground.withOpacity(0.6),
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Status: $status',
                    style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                      color: status == 'approved' ? Colors.green : Colors.orange,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ListView(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      ProfileWidget(
                        icon: Icons.edit,
                        title: 'Edit Profile',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const EditProfileScreen()),
                        ),
                      ),
                      ProfileWidget(
                        icon: Icons.info,
                        title: 'About',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const AboutScreen()),
                        ),
                      ),
                      ProfileWidget(
                        icon: Icons.headset,
                        title: 'Support',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SupportScreen()),
                        ),
                      ),
                      ProfileWidget(
                        icon: Icons.lock,
                        title: 'Privacy',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const PrivacyPolicyScreen()),
                        ),
                      ),
                      ProfileWidget(
                        icon: Icons.delete,
                        title: 'Delete Account',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const DeleteAccountScreen()),
                        ),
                      ),
                      ProfileWidget(
                        icon: Icons.settings,
                        title: 'Settings',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SettingsScreen()),
                        ),
                      ),
                      ProfileWidget(
                        icon: Icons.logout,
                        title: 'Logout',
                        onTap: _logout,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ProfileWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;

  const ProfileWidget({super.key, required this.icon, required this.title, this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: Icon(icon, color: Theme.of(context).colorScheme.onBackground, size: 24),
      title: Text(
        title,
        style: Theme.of(context).textTheme.bodyLarge!.copyWith(
          color: Theme.of(context).colorScheme.onBackground,
          fontSize: 16,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 24),
      onTap: onTap ?? () {},
    );
  }
}