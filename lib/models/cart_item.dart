import 'package:flutter_application_1/models/product.dart';

class CartItem {
  const CartItem({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.totalPrice,
    this.formattedTotalPrice,
    this.product,
  });

  final int id;
  final int productId;
  final int quantity;
  final double totalPrice;
  final String? formattedTotalPrice;
  final Product? product;

  factory CartItem.fromMap(Map<String, dynamic> map) {
    final productMap = map['product'] as Map<String, dynamic>?;
    double parsePrice(dynamic value) {
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '') ?? 0.0;
    }

    return CartItem(
      id: map['id'] is int
          ? map['id'] as int
          : int.tryParse(map['id']?.toString() ?? '') ?? 0,
      productId: map['product_id'] is int
          ? map['product_id'] as int
          : int.tryParse(map['product_id']?.toString() ?? '') ?? 0,
      quantity: map['quantity'] is int
          ? map['quantity'] as int
          : int.tryParse(map['quantity']?.toString() ?? '') ?? 1,
      totalPrice: parsePrice(map['total_price']),
      formattedTotalPrice: map['formatted_total_price']?.toString(),
      product: productMap != null ? Product.fromMap(productMap) : null,
    );
  }
}
