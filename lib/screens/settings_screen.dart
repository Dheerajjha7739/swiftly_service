import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import 'package:provider/provider.dart';
import 'package:swiftly_service/theme/theme_provider.dart';
import 'package:swiftly_service/widgets/custom_scaffold.dart';
import 'package:swiftly_service/screens/language_screen.dart'; // Import LanguageScreen

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return CustomScaffold(
      appBarTitle: 'Settings',
      showAppBar: true,
      useImageBackground: false,
      child: Container(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(
                  child: Text(
                    'Settings',
                    style: Theme.of(context)
                        .textTheme
                        .headlineMedium!
                        .copyWith(color: Theme.of(context).colorScheme.onBackground),
                  ),
                ),
                const SizedBox(height: 20),
                FadeInUp(
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    color: Theme.of(context).cardColor,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          SwitchListTile(
                            title: Text(
                              'Dark Mode',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            ),
                            value: themeProvider.themeMode == ThemeMode.dark,
                            onChanged: (value) => themeProvider.toggleTheme(value),
                            activeColor: Theme.of(context).colorScheme.primary,
                            tileColor: Theme.of(context).cardColor,
                          ),
                          const SizedBox(height: 10), // Add spacing between items
                          ListTile(
                            title: Text(
                              'Language',
                              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => const LanguageScreen()),
                              );
                            },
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
    );
  }
}