import 'package:cafenest_app/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cafenest_app/models/product_model.dart';

class FirestoreService {
  FirestoreService._();

  static final FirestoreService instance = FirestoreService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Future<void> saveUser(UserModel user) async {
    await _users.doc(user.uid).set(user.toMap());
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _users.doc(uid).get();

    if (!doc.exists) return null;

    return UserModel.fromMap(doc.data()!);
  }

  Future<void> updateUser(UserModel user) async {
    await _users.doc(user.uid).update(user.toMap());
  }

  Future<void> deleteUser(String uid) async {
    await _users.doc(uid).delete();
  }

  Future<List<ProductModel>> getProducts() async {
    final snapshot = await _products.get();

    final list = snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();

    list.sort((a, b) => b.totalSold.compareTo(a.totalSold));
    return list;
  }

  Stream<List<ProductModel>> streamProducts() {
    return _products.snapshots().map((snapshot) {
      final list = snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
          .toList();

      list.sort((a, b) => b.totalSold.compareTo(a.totalSold));
      return list;
    });
  }

  Future<void> addProduct(ProductModel product) async {
    if (product.id.isNotEmpty) {
      await _products.doc(product.id).set(product.toMap());
    } else {
      await _products.add(product.toMap());
    }
  }

  Future<void> updateProduct(ProductModel product) async {
    await _products.doc(product.id).update(product.toMap());
  }

  Future<void> deleteProduct(String id) async {
    await _products.doc(id).delete();
  }
}