import 'package:flutter/material.dart';

class FilterProvider extends ChangeNotifier {
  String _selectedCategory = 'All';

  String get selectedCategory => _selectedCategory;

  void setCategory(String category) {
    _selectedCategory = category;
    notifyListeners(); // This notifies all screens (Home, Search, etc.) to rebuild
  }

  void reset() {
    _selectedCategory = 'All';
    notifyListeners();
  }
}