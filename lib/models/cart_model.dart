import 'package:cafenest_app/models/product_model.dart';

class CartModel {
  final ProductModel product;
  int quantity;

  CartModel({
    required this.product,
    this.quantity = 1,
  });

  double get subtotal => product.price * quantity;
}