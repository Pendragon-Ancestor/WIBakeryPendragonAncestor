/// Model data untuk produk dari file JSON asset
/// Digunakan untuk memenuhi requirement Pertemuan 9: 
/// - fromJson untuk parsing dari JSON
/// - toJson untuk konversi ke JSON
class ProductJsonModel {
  final int id;
  final String name;
  final String description;
  final double price;
  final String image;
  final String category;
  final double rating;
  final int sold;

  const ProductJsonModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    required this.rating,
    required this.sold,
  });

  /// Factory constructor untuk membuat instance dari JSON Map
  factory ProductJsonModel.fromJson(Map<String, dynamic> json) {
    return ProductJsonModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      image: json['image'] as String,
      category: json['category'] as String,
      rating: (json['rating'] as num).toDouble(),
      sold: json['sold'] as int,
    );
  }

  /// Method untuk mengkonversi instance ke JSON Map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'image': image,
      'category': category,
      'rating': rating,
      'sold': sold,
    };
  }

  /// Format harga ke Rupiah
  String get formattedPrice {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  /// Icon rating bintang
  String get ratingStars {
    final fullStars = rating.floor();
    return '⭐' * fullStars;
  }
}

/// Wrapper class untuk daftar produk dari JSON
class ProductListJson {
  final List<ProductJsonModel> data;

  const ProductListJson({required this.data});

  /// Factory constructor untuk parsing JSON dengan struktur {"data": [...]}
  factory ProductListJson.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List;
    final products = dataList
        .map((item) => ProductJsonModel.fromJson(item as Map<String, dynamic>))
        .toList();
    
    return ProductListJson(data: products);
  }

  /// Method untuk konversi kembali ke JSON
  Map<String, dynamic> toJson() {
    return {
      'data': data.map((product) => product.toJson()).toList(),
    };
  }
}
