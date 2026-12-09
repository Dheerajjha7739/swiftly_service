import 'package:flutter/material.dart';
import 'dart:io';

class UploadProvider with ChangeNotifier {
  bool _isLoading = false;
  Map<String, File?> _documents = {'idProof': null, 'license': null, 'certificate': null};

  bool get isLoading => _isLoading;
  Map<String, File?> get documents => _documents;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setDocument(String type, File? file) {
    _documents[type] = file;
    notifyListeners();
  }

  void clearDocuments() {
    _documents = {'idProof': null, 'license': null, 'certificate': null};
    notifyListeners();
  }
}