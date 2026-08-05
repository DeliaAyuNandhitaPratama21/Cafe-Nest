import 'package:cloud_firestore/cloud_firestore.dart';

class ProductSeeder {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static final List<Map<String, dynamic>> _dummyProducts = [
    {
      'id': 'prod_1',
      'category': 'Coffee',
      'description': 'Kopi espresso lokal dipadukan dengan susu segar dan gula aren alami.',
      'imageUrl': 'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=600',
      'isAvailable': true,
      'isPopular': true,
      'name': 'Kopi Susu Aren',
      'price': 18000,
      'rating': 4.8,
      'totalSold': 320,
    },
    {
      'id': 'prod_2',
      'category': 'Coffee',
      'description': 'Ekstrak espresso murni dengan air mineral dingin yang menyegarkan.',
      'imageUrl': 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=600',
      'isAvailable': true,
      'isPopular': true,
      'name': 'Iced Americano',
      'price': 15000,
      'rating': 4.6,
      'totalSold': 210,
    },
    {
      'id': 'prod_3',
      'category': 'Coffee',
      'description': 'Perpaduan espresso kaya rasa dengan tekstur foamy milk lembut.',
      'imageUrl': 'https://images.unsplash.com/photo-1534778101976-62847782c213?q=80&w=600',
      'isAvailable': true,
      'isPopular': false,
      'name': 'Cappuccino',
      'price': 22000,
      'rating': 4.7,
      'totalSold': 145,
    },
    {
      'id': 'prod_4',
      'category': 'Non Coffee',
      'description': 'Bubuk matcha autentik Jepang dipadukan dengan susu segar creamy.',
      'imageUrl': 'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?q=80&w=600',
      'isAvailable': true,
      'isPopular': true,
      'name': 'Matcha Latte Ice',
      'price': 24000,
      'rating': 4.9,
      'totalSold': 280,
    },
    {
      'id': 'prod_5',
      'category': 'Non Coffee',
      'description': 'Cokelat kaya rasa dipadukan dengan susu hangat/dingin.',
      'imageUrl': 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?q=80&w=600',
      'isAvailable': true,
      'isPopular': false,
      'name': 'Signature Chocolate',
      'price': 23000,
      'rating': 4.7,
      'totalSold': 190,
    },
    {
      'id': 'prod_6',
      'category': 'Non Coffee',
      'description': 'Teh hitam aromatik bercampur susu segar khas Thailand.',
      'imageUrl': 'https://images.unsplash.com/photo-1558857563-b371033873b8?q=80&w=600',
      'isAvailable': true,
      'isPopular': false,
      'name': 'Thai Milk Tea',
      'price': 16000,
      'rating': 4.5,
      'totalSold': 115,
    },
    {
      'id': 'prod_7',
      'category': 'Food',
      'description': 'Croissant renyah bertabur butter premium Perancis.',
      'imageUrl': 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=600',
      'isAvailable': true,
      'isPopular': true,
      'name': 'Butter Croissant',
      'price': 20000,
      'rating': 4.8,
      'totalSold': 175,
    },
    {
      'id': 'prod_8',
      'category': 'Food',
      'description': 'Spaghetti lezat dengan saus daging bolognese kaya bumbu.',
      'imageUrl': 'https://images.unsplash.com/photo-1621996346565-e3def6164284?q=80&w=600',
      'isAvailable': true,
      'isPopular': false,
      'name': 'Spaghetti Bolognese',
      'price': 32000,
      'rating': 4.6,
      'totalSold': 90,
    },
    {
      'id': 'prod_9',
      'category': 'Dessert',
      'description': 'Kue keju khas New York yang creamy dan lumer di mulut.',
      'imageUrl': 'https://images.unsplash.com/photo-1533134242443-d4fd215305ad?q=80&w=600',
      'isAvailable': true,
      'isPopular': false,
      'name': 'Classic Cheesecake',
      'price': 28000,
      'rating': 4.9,
      'totalSold': 130,
    },
    {
      'id': 'prod_10',
      'category': 'Dessert',
      'description': 'Fudgy brownie cokelat dengan topping kacang almond renyah.',
      'imageUrl': 'https://images.unsplash.com/photo-1606313564200-e75d5e30476c?q=80&w=600',
      'isAvailable': true,
      'isPopular': false,
      'name': 'Fudgy Brownie',
      'price': 18000,
      'rating': 4.7,
      'totalSold': 160,
    },
  ];

  static Future<void> seedProducts() async {
    try {
      final collection = _db.collection('products');

      final snapshot = await collection.get();
      WriteBatch deleteBatch = _db.batch();
      for (var doc in snapshot.docs) {
        deleteBatch.delete(doc.reference);
      }
      await deleteBatch.commit();

      WriteBatch insertBatch = _db.batch();
      for (var product in _dummyProducts) {
        DocumentReference docRef = collection.doc(product['id']);
        insertBatch.set(docRef, product);
      }
      await insertBatch.commit();

      print('BERSIH TOTAL: Semua data lama terhapus & Tepat 10 Produk berhasil masuk!');
    } catch (e) {
      print('Gagal reset produk: $e');
    }
  }
}