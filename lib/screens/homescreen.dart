import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swiftly_service/screens/profilescreen.dart';
import 'package:swiftly_service/screens/signin_screen.dart';
import 'package:swiftly_service/screens/serviceSelection_screen.dart'; // Import ServiceSelectionScreen
import 'package:swiftly_service/widgets/custom_scaffold.dart';
import 'package:provider/provider.dart';
import 'package:swiftly_service/theme/theme_provider.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _serviceType;
  String _currentLocation = 'Fetching location...';
  String _greeting = 'Fetching time...';
  String _username = 'User'; // Default username
  bool _isSearching = false;
  bool _isLoading = true;
  bool _isLoadingLocation = true;
  int _selectedIndex = 0;
  TextEditingController _searchController = TextEditingController();

  // Replace with your method to securely load the API key (e.g., from .env file)
  final String _googleApiKey = "AIzaSyBMxEOqHolFZ4biqluGmczpfsue28CVU3I"; // TODO: Secure this

  @override
  void initState() {
    super.initState();
    _fetchUserData();
    _updateGreeting();
  }

  Future<void> _fetchUserData() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User not authenticated. Please sign in.')),
          );
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SignInScreen()));
        }
        setState(() {
          _currentLocation = 'User not logged in';
          _username = 'User';
          _isLoading = false;
          _isLoadingLocation = false;
        });
        return;
      }

      final providerId = user.uid;
      final doc = await FirebaseFirestore.instance.collection('users').doc(providerId).get();
      if (doc.exists) {
        final data = doc.data();
        setState(() {
          _serviceType = data?['serviceType'] as String? ?? 'Not Set';
          _username = data?['name'] ?? 'User'; // Assuming 'name' field exists
          _currentLocation = data?['location'] ?? 'Unknown Location';
          _isLoading = false;
          _isLoadingLocation = false;
        });
      } else {
        setState(() {
          _serviceType = 'No service type set';
          _currentLocation = 'User data not found';
          _isLoading = false;
          _isLoadingLocation = false;
        });
      }
    } on FirebaseException catch (e) {
      print('Firestore error: $e');
      if (e.code == 'permission-denied' && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permission denied. Please check your account or contact support.')),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error fetching data: $e')),
        );
      }
      setState(() {
        _isLoading = false;
        _isLoadingLocation = false;
      });
    } catch (e) {
      print('Unexpected error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Unexpected error: $e')),
        );
      }
      setState(() {
        _isLoading = false;
        _isLoadingLocation = false;
      });
    }
  }

  void _updateGreeting() {
    final hour = DateTime.now().hour;
    setState(() {
      if (hour < 12) {
        _greeting = 'Good Morning';
      } else if (hour < 17) {
        _greeting = 'Good Afternoon';
      } else if (hour < 21) {
        _greeting = 'Good Evening';
      } else {
        _greeting = 'Good Night';
      }
    });
  }

  void _selectLocation(Prediction prediction) {
    setState(() {
      _currentLocation = prediction.description ?? 'Unknown Location';
      _isSearching = false;
      _searchController.clear();
    });

    // Update Firestore with the new location
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      FirebaseFirestore.instance.collection('users').doc(user.uid).update({
        'location': _currentLocation,
      });
    }
  }

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return; // Avoid re-navigating to the same tab

    if (index == 1) { // Profile tab
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen(userId: userId)),
        ).then((_) {
          // When returning from ProfileScreen, reset to Home tab
          setState(() {
            _selectedIndex = 0;
          });
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not authenticated')),
        );
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SignInScreen()));
      }
    } else if (index == 2 || index == 3) {
      // Chat and History tabs (placeholder functionality)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${index == 2 ? "Chat" : "History"} feature coming soon!')),
      );
      setState(() => _selectedIndex = 0); // Return to Home tab
    } else {
      setState(() => _selectedIndex = index);
    }
  }

  void _navigateToServiceSelection() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ServiceSelectionScreen()),
    ).then((_) {
      // Refresh service type when returning from ServiceSelectionScreen
      _fetchUserData();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return CustomScaffold(
      showAppBar: _selectedIndex == 0,
      useImageBackground: false,
      appBarTitle: '',
      customAppBar: _selectedIndex == 0
          ? AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        elevation: 0,
        title: Row(
          children: [
            Expanded(
              child: _isSearching
                  ? Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.7),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GooglePlaceAutoCompleteTextField(
                      textEditingController: _searchController,
                      googleAPIKey: _googleApiKey,
                      inputDecoration: InputDecoration(
                        hintText: 'Search location...',
                        hintStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                          color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.7),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.onPrimary, width: 1),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                              color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.5), width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(color: Theme.of(context).colorScheme.onPrimary, width: 2),
                        ),
                        filled: true,
                        fillColor: Colors.white.withOpacity(0.9),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.close,
                            color: Colors.black,
                          ),
                          onPressed: () {
                            setState(() {
                              _searchController.clear();
                              _isSearching = false;
                              _fetchUserData();
                            });
                          },
                        ),
                      ),
                      textStyle: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Colors.black,
                        fontSize: 14,
                      ),
                      debounceTime: 500,
                      isLatLngRequired: true,
                      getPlaceDetailWithLatLng: (prediction) {
                        _selectLocation(prediction);
                      },
                      itemClick: (prediction) {
                        _selectLocation(prediction);
                      },
                      itemBuilder: (context, index, prediction) {
                        return Container(
                          padding: const EdgeInsets.all(10),
                          color: Theme.of(context).colorScheme.surface,
                          child: Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 7),
                              Expanded(child: Text(prediction.description ?? '')),
                            ],
                          ),
                        );
                      },
                      seperatedBuilder: const Divider(),
                      isCrossBtnShown: false,
                    ),
                  ),
                ],
              )
                  : GestureDetector(
                onTap: () {
                  setState(() {
                    _isSearching = true;
                    _searchController.text = _currentLocation;
                  });
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: Theme.of(context).colorScheme.onPrimary.withOpacity(0.7),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    _isLoadingLocation
                        ? Shimmer.fromColors(
                      baseColor: Colors.grey[300]!,
                      highlightColor: Colors.grey[100]!,
                      child: Container(
                        width: 120,
                        height: 14,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      _currentLocation,
                      style: Theme.of(context).textTheme.bodyLarge!.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.notifications,
                color: Theme.of(context).colorScheme.onPrimary,
                size: 24,
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notifications coming soon!')),
                );
              },
            ),
          ],
        ),
        centerTitle: true,
      )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
         // BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),// chat screen
          //BottomNavigationBarItem(icon: Icon(Icons.history), label: 'History'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Theme.of(context).colorScheme.onBackground.withOpacity(0.5),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 8,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
      ),
      child: IndexedStack(
        index: _selectedIndex,
        children: [
          // Home Content
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator(color: Colors.white))
                    : SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      FadeInDown(
                        duration: const Duration(milliseconds: 500),
                        child: Text(
                          '$_greeting, $_username!',
                          style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                            color: Theme.of(context).colorScheme.onBackground,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Service Details',
                        style: Theme.of(context).textTheme.labelLarge!.copyWith(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeInUp(
                        duration: const Duration(milliseconds: 600),
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                GestureDetector(
                                  onTap: _navigateToServiceSelection, // Navigate to ServiceSelectionScreen on tap
                                  child: Text(
                                    'Service Type: $_serviceType',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Theme.of(context).colorScheme.onSurface,
                                      decorationColor: Theme.of(context).colorScheme.primary,
                                    ),
                                  ),
                                ),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.green[50],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Status: Approved',
                                style: TextStyle(
                                  color: Colors.green[700],
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  ),
                                )
                               ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // ProfileScreen placeholder (handled via navigation in _onItemTapped)
          const Center(child: Text('Profile Screen')),
          // ChatScreen placeholder
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: const Center(child: Text('Chat Screen')),
          ),
          // HistoryScreen placeholder
          Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: const Center(child: Text('History Screen')),
          ),
        ],
      ),
    );
  }
}