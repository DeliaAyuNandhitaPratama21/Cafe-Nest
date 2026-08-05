import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cafenest_app/models/cart_model.dart';

class OrderModel {
  final String id;
  final String userId;
  final List<CartModel> items;
  final double totalPrice;
  final String paymentMethod;
  final String address;
  final String deliveryType;
  final String note;
  final String status;
  final DateTime createdAt;
  final String userName;
  final String userEmail;

  OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalPrice,
    required this.paymentMethod,
    required this.address,
    required this.deliveryType,
    required this.note,
    required this.status,
    required this.createdAt,
    required this.userName,
    required this.userEmail,
  });

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "userName": userName,
      "userEmail": userEmail,
      "totalPrice": totalPrice,
      "paymentMethod": paymentMethod,
      "address": address,
      "deliveryType": deliveryType,
      "note": note,
      "status": status,
      "createdAt": Timestamp.fromDate(createdAt),
      "items": items
          .map(
            (e) => {
              "productId": e.product.id,
              "name": e.product.name,
              "price": e.product.price,
              "imageUrl": e.product.imageUrl,
              "quantity": e.quantity,
            },
          )
          .toList(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map, String id) {
    return OrderModel(
      id: id,
      userId: map["userId"] ?? "",
      items: [],
      totalPrice: (map["totalPrice"] as num).toDouble(),
      paymentMethod: map["paymentMethod"] ?? "",
      address: map["address"] ?? "",
      deliveryType: map["deliveryType"] ?? "",
      note: map["note"] ?? "",
      status: map["status"] ?? "",
      createdAt: (map["createdAt"] as Timestamp).toDate(),
      userName: map["userName"]  ?? "",
      userEmail: map["userEmail"] ?? "",
    );
  }
}
