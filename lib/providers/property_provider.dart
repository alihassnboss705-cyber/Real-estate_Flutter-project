import 'package:flutter/material.dart';
import 'dart:io';
import '../models/property.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';

class PropertyProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();
  
  List<Property> _properties = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Property> get properties => _properties;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  PropertyProvider() {
    fetchProperties();
  }

  Future<void> fetchProperties() async {
    try {
      _isLoading = true;
      notifyListeners();
      
      _properties = await _firestoreService.getProperties();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addProperty({
    required String title,
    required String description,
    required double price,
    required String location,
    required File? imageFile,
    required String ownerId,
    required String ownerName,
    required String ownerPhone,
  }) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      String imageUrl = '';
      if (imageFile != null) {
        imageUrl = await _storageService.uploadPropertyImage(imageFile);
      }

      final property = Property(
        id: '',
        title: title,
        description: description,
        price: price,
        location: location,
        imageUrl: imageUrl,
        ownerId: ownerId,
        ownerName: ownerName,
        ownerPhone: ownerPhone,
        createdAt: DateTime.now(),
      );

      await _firestoreService.addProperty(property);
      await fetchProperties(); // Refresh the list
      
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
