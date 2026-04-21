import 'package:flutter/material.dart';
import '../services/api_service.dart';

class FavoritesProvider with ChangeNotifier {
  final Set<String> _favoriteIds = {};

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> toggleFavorite(String id) async {
    if (_favoriteIds.contains(id)) {
      _favoriteIds.remove(id);
      notifyListeners();
      await ApiService.removeFavorite(id);
    } else {
      _favoriteIds.add(id);
      notifyListeners();
      await ApiService.addFavorite(id);
    }
  }
}
