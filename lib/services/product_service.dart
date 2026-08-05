import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';

class ProductService {
  ProductService._();

  static final ProductService instance = ProductService._();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final FirebaseStorage _storage = FirebaseStorage.instance;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');

  Future<String> uploadImage(File image) async {
    final fileName = DateTime.now().millisecondsSinceEpoch.toString();

    final ref = _storage.ref().child('products/$fileName.jpg');

    await ref.putFile(image);

    return await ref.getDownloadURL();
  }

  Future<void> addProduct({
    required String name,
    required String category,
    required String description,
    required int price,
    required File image,
    required bool isPopular,
    required bool isAvailable,
    required double rating,
  }) async {
    String imageUrl = await uploadImage(image);

    await _products.add({
      "name": name,
      "category": category,
      "description": description,
      "price": price,
      "imageUrl": imageUrl,
      "isPopular": isPopular,
      "isAvailable": isAvailable,
      "rating": rating,
      "totalSold": 0,
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamProducts() {
    return _products.orderBy('name').snapshots();
  }

  Future<void> updateProduct({
    required String id,
    required String name,
    required String category,
    required String description,
    required int price,
    File? image,
    required bool isPopular,
    required bool isAvailable,
    required double rating,
    required String currentImageUrl,
  }) async {
    String imageUrl = currentImageUrl;

    if (image != null) {
      imageUrl = await uploadImage(image);
    }

    await _products.doc(id).update({
      "name": name,
      "category": category,
      "description": description,
      "price": price,
      "imageUrl": imageUrl,
      "isPopular": isPopular,
      "isAvailable": isAvailable,
      "rating": rating,
    });
  }

  Future<void> deleteProduct(String id) async {
    await _products.doc(id).delete();
  }
}