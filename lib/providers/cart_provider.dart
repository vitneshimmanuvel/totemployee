import 'package:flutter/material.dart';
import '../models/menu_item.dart';

class CartProvider with ChangeNotifier {
  final Map<String, CartItem> _items = {};

  Map<String, CartItem> get items => _items;
  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get totalAmount => _items.values.fold(0, (sum, item) => sum + item.total);

  List<CartItem> get cartItems => _items.values.toList();

  void addToCart(MenuItem item) {
    if (_items.containsKey(item.id)) {
      _items[item.id]!.quantity++;
    } else {
      _items[item.id] = CartItem(item: item);
    }
    notifyListeners();
  }

  void removeFromCart(String itemId) {
    if (_items.containsKey(itemId)) {
      if (_items[itemId]!.quantity > 1) {
        _items[itemId]!.quantity--;
      } else {
        _items.remove(itemId);
      }
      notifyListeners();
    }
  }

  void deleteItem(String itemId) {
    _items.remove(itemId);
    notifyListeners();
  }

  int getQuantity(String itemId) {
    return _items[itemId]?.quantity ?? 0;
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
