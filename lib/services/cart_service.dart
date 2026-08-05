import 'package:cafenest_app/models/cart_model.dart';
import 'package:cafenest_app/models/product_model.dart';
import 'package:flutter/material.dart';

class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();

  final List<CartModel> _items = [];

  List<CartModel> get items => _items;

  void addProduct(ProductModel product) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {
      _items[index].quantity++;
    } else {
      _items.add(
        CartModel(product: product),
      );
    }

    notifyListeners();
  }

  void removeProduct(ProductModel product) {
    _items.removeWhere(
      (item) => item.product.id == product.id,
    );

    notifyListeners();
  }

  void increase(ProductModel product) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  void decrease(ProductModel product) {
    final index = _items.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index == -1) return;

    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }

    notifyListeners();
  }

  double get totalPrice {
    double total = 0;

    for (final item in _items) {
      total += item.subtotal;
    }

    return total;
  }

  int get totalItem {
    int total = 0;

    for (final item in _items) {
      total += item.quantity;
    }

    return total;
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}