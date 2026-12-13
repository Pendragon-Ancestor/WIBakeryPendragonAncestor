class ProductModel {
  /// ID dokumen Firestore. Null untuk data SQLite lama (cart/checkout lokal).
  final String? docId;
  final int? productId;
  final int categoryId;
  final String productName;
  final String? description;
  final double price;
  final String? image;
  final String status;
  final int sold;
  final double rating;
  final String createdAt;
  // Joined fields
  final String? categoryName;
  final int? stock;

  const ProductModel({
    this.docId,
    this.productId,
    required this.categoryId,
    required this.productName,
    this.description,
    required this.price,
    this.image,
    this.status = 'active',
    this.sold = 0,
    this.rating = 0.0,
    required this.createdAt,
    this.categoryName,
    this.stock,
  });

  /// Baca dokumen Firestore. Nilai cadangan untuk field kosong agar
  /// aplikasi tidak berhenti ketika field belum terisi (Modul 12).
  factory ProductModel.fromFirestore(String id, Map<String, dynamic> map) {
    return ProductModel(
      docId: id,
      productId: (map['product_id'] as num?)?.toInt(),
      categoryId: (map['category_id'] as num?)?.toInt() ?? 0,
      productName: map['product_name'] as String? ?? '(tanpa nama)',
      description: map['description'] as String?,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      image: map['image'] as String?,
      status: map['status'] as String? ?? 'active',
      sold: (map['sold'] as num?)?.toInt() ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'] as String? ??
          DateTime.now().toIso8601String(),
      categoryName: map['category_name'] as String?,
      stock: (map['stock'] as num?)?.toInt(),
    );
  }

  /// Tulis ke Firestore. Tanpa `product_id` karena ID dokumen yang dipakai.
  Map<String, dynamic> toFirestore() {
    return {
      'category_id': categoryId,
      if (categoryName != null) 'category_name': categoryName,
      'product_name': productName,
      'description': description,
      'price': price,
      'image': image,
      'status': status,
      'sold': sold,
      'rating': rating,
      'created_at': createdAt,
      if (stock != null) 'stock': stock,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      productId: map['product_id'] as int?,
      categoryId: map['category_id'] as int,
      productName: map['product_name'] as String,
      description: map['description'] as String?,
      price: (map['price'] as num).toDouble(),
      image: map['image'] as String?,
      status: map['status'] as String? ?? 'active',
      sold: map['sold'] as int? ?? 0,
      rating: (map['rating'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['created_at'] as String? ?? DateTime.now().toIso8601String(),
      categoryName: map['category_name'] as String?,
      stock: map['quantity'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (productId != null) 'product_id': productId,
      'category_id': categoryId,
      'product_name': productName,
      'description': description,
      'price': price,
      'image': image,
      'status': status,
      'sold': sold,
      'rating': rating,
      'created_at': createdAt,
    };
  }

  bool get isActive => status == 'active';

  String get formattedPrice {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }
}
