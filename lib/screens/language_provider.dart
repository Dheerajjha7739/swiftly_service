// lib/providers/language_provider.dart
import 'package:flutter/material.dart';

class LanguageProvider with ChangeNotifier {
  Locale _locale = const Locale('en');

  Locale get locale => _locale;

  void setLocale(String language) {
    switch (language) {
      case 'Hindi':
        _locale = const Locale('hi', 'IN');
        break;
      case 'Marathi':
        _locale = const Locale('mr', 'IN');
        break;
      case 'Tamil':
        _locale = const Locale('ta', 'IN');
        break;
      case 'Telugu':
        _locale = const Locale('te', 'IN');
        break;
      case 'Bengali':
        _locale = const Locale('bn', 'IN');
        break;
      case 'Gujarati':
        _locale = const Locale('gu', 'IN');
        break;
      case 'Kannada':
        _locale = const Locale('kn', 'IN');
        break;
      case 'Malayalam':
        _locale = const Locale('ml', 'IN');
        break;
      case 'Odia':
        _locale = const Locale('or', 'IN');
        break;
      case 'Punjabi':
        _locale = const Locale('pa', 'IN');
        break;
      case 'Assamese':
        _locale = const Locale('as', 'IN');
        break;
      case 'Bhojpuri':
        _locale = const Locale('bh', 'IN');
        break;
      case 'Kashmiri':
        _locale = const Locale('ks', 'IN');
        break;
      case 'Konkani':
        _locale = const Locale('kok', 'IN');
        break;
      case 'Maithili':
        _locale = const Locale('mai', 'IN');
        break;
      case 'Manipuri':
        _locale = const Locale('mni', 'IN');
        break;
      case 'Nepali':
        _locale = const Locale('ne', 'IN');
        break;
      case 'Santhali':
        _locale = const Locale('sat', 'IN');
        break;
      case 'Sindhi':
        _locale = const Locale('sd', 'IN');
        break;
      case 'Urdu':
        _locale = const Locale('ur', 'IN');
        break;
      default:
        _locale = const Locale('en', 'US');
    }
    notifyListeners();
  }
}