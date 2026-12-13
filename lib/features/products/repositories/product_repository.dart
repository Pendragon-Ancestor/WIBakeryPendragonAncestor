import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart' show ConflictAlgorithm;
import '../../../core/database/database_helper.dart';
import '../../../core/models/product_model.dart';
import '../../../core/models/category_model.dart';

/// Repository katalog berbasis Cloud Firestore (Pertemuan 11–12),
/// dengan cermin SQLite lokal untuk fitur lama (cart/checkout memakai
/// product_id integer). Tulis admin masuk ke dua tempat: Firestore
/// adalah sumber bukti modul, SQLite menjaga kompatibilitas.
class ProductRepository {
  final FirebaseFirestore _firestore;
  final DatabaseHelper _dbHelper;

  ProductRepository({
    FirebaseFirestore? firestore,
    DatabaseHelper? dbHelper,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _dbHelper = dbHelper ?? DatabaseHelper.instance;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');
  CollectionReference<Map<String, dynamic>> get _categories =>
      _firestore.collection('categories');

  // ---------- Baca real-time (Modul 12) ----------

  /// Stream katalog aktif: where status == active, urut sold desc, limit 100.
  /// ponytail: satu kueri sederhana tanpa composite index; tambah index
  /// di konsol bila nanti filter gabungan (category + sold) dipakai.
  Stream<List<ProductModel>> watchActiveProducts() {
    return _products
        .where('status', isEqualTo: 'active')
        .orderBy('sold', descending: true)
        .limit(100)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ProductModel.fromFirestore(d.id, d.data()))
            .toList());
  }

  /// Stream semua produk untuk admin (termasuk inactive).
  Stream<List<ProductModel>> watchAllProducts() {
    return _products
        .orderBy('sold', descending: true)
        .limit(200)
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => ProductModel.fromFirestore(d.id, d.data()))
            .toList());
  }

  Stream<List<CategoryModel>> watchCategories() {
    return _categories
        .where('status', isEqualTo: 1)
        .orderBy('category_name')
        .snapshots()
        .map((snap) => snap.docs
            .map((d) => CategoryModel.fromFirestore(d.id, d.data()))
            .toList());
  }

  /// Baca sekali jalan (hemat kuota) untuk detail produk.
  Future<ProductModel?> getProductByDocId(String docId) async {
    final doc = await _products.doc(docId).get();
    if (!doc.exists) return null;
    return ProductModel.fromFirestore(doc.id, doc.data()!);
  }

  // ---------- Tulis (Modul 11) ----------

  /// Tambah produk: SQLite dulu untuk dapat product_id integer,
  /// lalu simpan ke Firestore dengan doc().set() menyertakan id cermin itu.
  Future<String> createProduct(ProductModel product, int initialStock) async {
    final db = await _dbHelper.database;
    final localId = await db.insert('product', product.toMap());
    await db.insert('product_stock', {
      'product_id': localId,
      'quantity': initialStock,
      'min_stock': 5,
      'updated_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);

    final ref = _products.doc(); // ID otomatis Firestore
    final data = product.toFirestore()
      ..['product_id'] = localId
      ..['stock'] = initialStock;
    await ref.set(data);
    return ref.id;
  }

  /// Perbarui sebagian field (merge) agar field lama tidak terhapus.
  Future<void> updateProductFirestore(ProductModel product) async {
    if (product.docId == null) return;
    await _products.doc(product.docId).set(
      product.toFirestore(),
      SetOptions(merge: true),
    );
  }

  Future<void> updateStockFirestore(String docId, int newQuantity) async {
    await _products.doc(docId).update({'stock': newQuantity});
  }

  Future<void> updateStatusFirestore(String docId, String status) async {
    await _products.doc(docId).update({'status': status});
  }

  Future<void> deleteProductFirestore(String docId) async {
    await _products.doc(docId).delete();
  }

  // ---------- Cermin SQLite (kompatibilitas fitur lama) ----------

  Future<void> mirrorUpdateProduct(ProductModel product) async {
    if (product.productId == null) return;
    final db = await _dbHelper.database;
    await db.update(
      'product',
      product.toMap(),
      where: 'product_id = ?',
      whereArgs: [product.productId],
    );
  }

  Future<void> mirrorUpdateStock(int productId, int newQuantity) async {
    final db = await _dbHelper.database;
    await db.update(
      'product_stock',
      {
        'quantity': newQuantity,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> mirrorUpdateStatus(int productId, String status) async {
    final db = await _dbHelper.database;
    await db.update(
      'product',
      {'status': status},
      where: 'product_id = ?',
      whereArgs: [productId],
    );
  }

  Future<void> mirrorDeleteProduct(int productId) async {
    final db = await _dbHelper.database;
    await db.delete('product_stock',
        where: 'product_id = ?', whereArgs: [productId]);
    await db.delete('product',
        where: 'product_id = ?', whereArgs: [productId]);
  }

  // ---------- Seed katalog awal ke Firestore ----------

  /// Isi katalog dari data SQLite yang sudah ada bila collection kosong.
  /// Dipakai sekali saat pertama migrasi agar katalog tidak kosong.
  /// Di web (tanpa SQLite) seed dari assets/data/products.json.
  Future<bool> seedFromLocalIfEmpty() async {
    final probe = await _products.limit(1).get();
    if (probe.docs.isNotEmpty) return false;

    if (kIsWeb) return _seedFromJsonAsset();

    final db = await _dbHelper.database;
    final rows = await db.rawQuery('''
      SELECT p.*, ps.quantity FROM product p
      LEFT JOIN product_stock ps ON p.product_id = ps.product_id
      ORDER BY p.sold DESC LIMIT 100
    ''');
    if (rows.isEmpty) return false;

    final batch = _firestore.batch();
    for (final row in rows) {
      final p = ProductModel.fromMap(row);
      final ref = _products.doc();
      batch.set(ref, p.toFirestore()
        ..['product_id'] = p.productId
        ..['stock'] = p.stock ?? 0);
    }
    await batch.commit();

    final cats = await db.query('category', where: 'status = 1');
    final catBatch = _firestore.batch();
    for (final row in cats) {
      final c = CategoryModel.fromMap(row);
      catBatch.set(_categories.doc(), c.toFirestore());
    }
    await catBatch.commit();
    return true;
  }

  /// Seed untuk web: baca products.json asset (format Pertemuan 9)
  /// lalu tulis ke Firestore. SQLite tidak tersedia di web.
  Future<bool> _seedFromJsonAsset() async {
    try {
      final raw = await rootBundle.loadString('assets/data/products.json');
      final decoded = json.decode(raw) as Map<String, dynamic>;
      final items = (decoded['data'] as List?) ?? const [];
      if (items.isEmpty) return false;

      final batch = _firestore.batch();
      final catNames = <String>{};
      for (final item in items) {
        final m = item as Map<String, dynamic>;
        final catName = m['category'] as String? ?? 'Lainnya';
        catNames.add(catName);
        batch.set(_products.doc(), {
          'product_id': (m['id'] as num?)?.toInt(),
          'category_id': catNames.length,
          'category_name': catName,
          'product_name': m['name'] ?? '(tanpa nama)',
          'description': m['description'],
          'price': (m['price'] as num?)?.toDouble() ?? 0,
          'image': m['image'],
          'status': 'active',
          'sold': (m['sold'] as num?)?.toInt() ?? 0,
          'rating': (m['rating'] as num?)?.toDouble() ?? 0.0,
          'created_at': DateTime.now().toIso8601String(),
          'stock': 20,
        });
      }
      await batch.commit();

      final catBatch = _firestore.batch();
      var i = 1;
      for (final name in catNames) {
        catBatch.set(_categories.doc(), {
          'category_id': i++,
          'category_name': name,
          'description': null,
          'image': null,
          'status': 1,
        });
      }
      await catBatch.commit();
      return true;
    } catch (e) {
      return false;
    }
  }
}
