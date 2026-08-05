class ProductModel {
  final String id;
  final String name;
  final String category;
  final String description;
  final double price;
  final String imageUrl;
  final bool isPopular;
  final bool isAvailable;
  final double rating;
  final int totalSold;

  ProductModel({
    required this.id,
    required this.name,
    required this.category,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isPopular = false,
    this.isAvailable = true,
    this.rating = 4.8,
    this.totalSold = 0,
  });

  factory ProductModel.fromMap(Map<String, dynamic> map, String id) {
    return ProductModel(
      id: id,
      name: (map['name'] ?? map['name '] ?? '').toString().trim(),
      category: (map['category'] ?? '').toString().trim(),
      description: (map['description'] ?? '').toString(),
      price: (map['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: (map['imageUrl'] ?? '').toString(),
      isPopular: map['isPopular'] is bool ? map['isPopular'] : false,
      isAvailable: map['isAvailable'] is bool ? map['isAvailable'] : true,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      totalSold: (map['totalSold'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isPopular': isPopular,
      'isAvailable': isAvailable,
      'rating': rating,
      'totalSold': totalSold,
    };
  }
}