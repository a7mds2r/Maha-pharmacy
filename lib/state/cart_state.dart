import 'package:flutter/material.dart';

import '../core/constants/app_constants.dart';
import '../models/cart_item.dart';
import '../models/medicine.dart';

class CartState extends ChangeNotifier {
  final List<CartItem> _items = [];

  CartState();

  List<CartItem> get items => List.unmodifiable(_items);

  int get totalItemCount => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.totalPrice);

  bool get isEligibleForFreeDelivery =>
      subtotal >= AppConstants.freeDeliveryThreshold;

  double get deliveryFee => _items.isEmpty || isEligibleForFreeDelivery
      ? 0.0
      : AppConstants.standardDeliveryFee;

  double get total => subtotal + deliveryFee;

  double get amountRemainingForFreeDelivery {
    final remaining = AppConstants.freeDeliveryThreshold - subtotal;
    return remaining > 0 ? remaining : 0.0;
  }

  double get freeDeliveryProgress {
    if (subtotal >= AppConstants.freeDeliveryThreshold) return 1.0;
    return (subtotal / AppConstants.freeDeliveryThreshold).clamp(0.0, 1.0);
  }

  void addToCart(Medicine medicine, {int quantity = 1}) {
    final existingIndex =
        _items.indexWhere((element) => element.medicine.id == medicine.id);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity += quantity;
    } else {
      _items.add(CartItem(medicine: medicine, quantity: quantity));
    }
    notifyListeners();
  }

  void updateQuantity(String medicineId, int quantity) {
    final index =
        _items.indexWhere((element) => element.medicine.id == medicineId);
    if (index >= 0) {
      if (quantity <= 0) {
        _items.removeAt(index);
      } else {
        _items[index].quantity = quantity;
      }
      notifyListeners();
    }
  }

  void incrementQuantity(String medicineId) {
    final index =
        _items.indexWhere((element) => element.medicine.id == medicineId);
    if (index >= 0) {
      _items[index].quantity += 1;
      notifyListeners();
    }
  }

  void decrementQuantity(String medicineId) {
    final index =
        _items.indexWhere((element) => element.medicine.id == medicineId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity -= 1;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  void removeFromCart(String medicineId) {
    _items.removeWhere((element) => element.medicine.id == medicineId);
    notifyListeners();
  }

  int getQuantity(String medicineId) {
    final index =
        _items.indexWhere((element) => element.medicine.id == medicineId);
    if (index >= 0) return _items[index].quantity;
    return 0;
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

