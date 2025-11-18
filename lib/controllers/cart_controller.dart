import 'dart:collection';
import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/components/api_service.dart';
import 'package:flutter_application_1/models/product.dart';
import 'package:flutter_application_1/models/cart_item.dart';

class CartController extends ChangeNotifier {
  CartController({ApiService? api}) : _api = api ?? ApiService();

  final ApiService _api;

  // Local cache of server cart items keyed by CartItem id
  final Map<int, CartItem> _serverItems = <int, CartItem>{};
  bool _loaded = false;

  UnmodifiableMapView<int, CartItem> get itemsById =>
      UnmodifiableMapView(_serverItems);
  Map<Product, int> get items => {
    for (final entry in _serverItems.entries)
      if (entry.value.product != null)
        entry.value.product!: entry.value.quantity,
  };
  bool get isLoaded => _loaded;

  double get totalPrice {
    double total = 0;
    for (final item in _serverItems.values) {
      total += item.totalPrice;
    }
    return total;
  }

  Future<void> refreshFromServer() async {
    final json = await _api.getCart();
    final data = json['data'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final items = (data['items'] as List<dynamic>? ?? <dynamic>[])
        .cast<Map<String, dynamic>>()
        .map(CartItem.fromMap)
        .toList();
    _serverItems
      ..clear()
      ..addEntries(items.map((e) => MapEntry(e.id, e)));
    _loaded = true;
    notifyListeners();
  }

  Future<void> add(Product product, {int quantity = 1}) async {
    await _api.addToCart(productId: product.id, quantity: quantity);
    await refreshFromServer();
  }

  Future<void> removeByCartItemId(int cartItemId) async {
    await _api.removeCartItem(cartItemId: cartItemId);
    await refreshFromServer();
  }

  Future<void> remove(Product product) async {
    final matches = _serverItems.entries.where(
      (e) => e.value.product?.id == product.id,
    );
    if (matches.isNotEmpty) {
      final id = matches.first.key;
      await removeByCartItemId(id);
    }
  }

  Future<void> updateQuantity(Product product, int quantity) async {
    if (quantity <= 0) {
      await remove(product);
      return;
    }
    final matches = _serverItems.entries.where(
      (e) => e.value.product?.id == product.id,
    );
    if (matches.isEmpty) {
      await add(product, quantity: quantity);
    } else {
      final id = matches.first.key;
      await _api.updateCartItem(cartItemId: id, quantity: quantity);
      await refreshFromServer();
    }
  }

  Future<void> clear() async {
    await _api.clearCartRemote();
    await refreshFromServer();
  }

  Future<void> checkout() async {
    await _api.checkoutCart();
    await refreshFromServer();
  }
}
