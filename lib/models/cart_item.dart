import 'medicine.dart';

class CartItem {
  final Medicine medicine;
  int quantity;
  bool isRxVerified;

  CartItem({
    required this.medicine,
    this.quantity = 1,
    this.isRxVerified = true,
  });

  double get totalPrice => medicine.price * quantity;
}
