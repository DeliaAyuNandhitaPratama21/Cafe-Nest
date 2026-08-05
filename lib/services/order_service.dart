import 'package:cafenest_app/models/cart_model.dart';
import 'package:cafenest_app/models/order_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class OrderService {
  OrderService._();

  static final OrderService instance = OrderService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection("orders");

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection("products");

  Future<void> createOrder({
    required List<CartModel> items,
    required double totalPrice,
    required String paymentMethod,
    required String address,
    required String deliveryType,
    required String note,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final order = OrderModel(
      id: "",
      userId: user.uid,
      userName: user.displayName ?? "",
      userEmail: user.email ?? "",
      items: items,
      totalPrice: totalPrice,
      paymentMethod: paymentMethod,
      address: address,
      deliveryType: deliveryType,
      note: note,
      status: paymentMethod == "Cash" ? "Diproses" : "Pembayaran Berhasil",
      createdAt: DateTime.now(),
    );

    await _orders.add(order.toMap());

    final batch = _firestore.batch();

    for (final item in items) {
      batch.update(_products.doc(item.product.id), {
        "totalSold": FieldValue.increment(item.quantity),
      });
    }

    await batch.commit();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamOrders() {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _orders
        .where("userId", isEqualTo: user.uid)
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  Future<OrderModel?> getLatestOrder() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return null;

    final snapshot = await _orders
        .where("userId", isEqualTo: user.uid)
        .orderBy("createdAt", descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    return OrderModel.fromMap(
      snapshot.docs.first.data(),
      snapshot.docs.first.id,
    );
  }
}
