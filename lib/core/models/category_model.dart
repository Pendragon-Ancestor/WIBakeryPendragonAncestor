class CategoryModel {
  /// ID dokumen Firestore. Null untuk data SQLite lama.
  final String? docId;
  final int? categoryId;
  final String categoryName;
  final String? description;
  final String? image;
  final bool status;

  const CategoryModel({
    this.docId,
    this.categoryId,
    required this.categoryName,
    this.description,
    this.image,
    this.status = true,
  });

  factory CategoryModel.fromFirestore(String id, Map<String, dynamic> map) {
    return CategoryModel(
      docId: id,
      categoryId: (map['category_id'] as num?)?.toInt(),
      categoryName: map['category_name'] as String? ?? '(tanpa nama)',
      description: map['description'] as String?,
      image: map['image'] as String?,
      status: ((map['status'] as num?)?.toInt() ?? 1) == 1,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      if (categoryId != null) 'category_id': categoryId,
      'category_name': categoryName,
      'description': description,
      'image': image,
      'status': status ? 1 : 0,
    };
  }

  factory CategoryModel.fromMap(Map<String, dynamic> map) {
    return CategoryModel(
      categoryId: map['category_id'] as int?,
      categoryName: map['category_name'] as String,
      description: map['description'] as String?,
      image: map['image'] as String?,
      status: (map['status'] as int? ?? 1) == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (categoryId != null) 'category_id': categoryId,
      'category_name': categoryName,
      'description': description,
      'image': image,
      'status': status ? 1 : 0,
    };
  }
}
