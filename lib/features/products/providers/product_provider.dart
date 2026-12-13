import 'dart:async';

import 'package:flutter/foundation.dart';
import '../../../core/models/product_model.dart';
import '../../../core/models/category_model.dart';
import '../repositories/product_repository.dart';

/// Provider katalog: dengar stream Firestore real-time (Pertemuan 12).
/// Stream dibuat SEKALI di konstruktor/lazy getter, bukan di build(),
/// agar tidak berlangganan berulang. Filter pencarian/kategori di memori.
class ProductProvider extends ChangeNotifier {
  final ProductRepository _productRepo;

  StreamSubscription<List<ProductModel>>? _productSub;
  StreamSubscription<List<CategoryModel>>? _categorySub;
  Stream<List<ProductModel>>? _activeStream;
  Stream<List<ProductModel>>? _allStream;

  List<ProductModel> _allProducts = [];
  List<ProductModel> _filteredProducts = [];
  List<ProductModel> _popularProducts = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';
  int? _selectedCategoryId;
  String _selectedCategoryName = 'Semua';
  bool _adminMode = false;

  ProductProvider({ProductRepository? repository})
      : _productRepo = repository ?? ProductRepository() {
    _startListening();
  }

  List<ProductModel> get allProducts => _allProducts;
  List<ProductModel> get filteredProducts => _filteredProducts;
  List<ProductModel> get popularProducts => _popularProducts;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  int? get selectedCategoryId => _selectedCategoryId;
  String get selectedCategoryName => _selectedCategoryName;
  bool get adminMode => _adminMode;

  /// Stream yang dipakai StreamBuilder di layar katalog.
  Stream<List<ProductModel>> get productStream =>
      _adminMode ? (_allStream ??= _productRepo.watchAllProducts()) : (_activeStream ??= _productRepo.watchActiveProducts());

  void _startListening() {
    _categorySub = _productRepo.watchCategories().listen(
      (cats) {
        _categories = cats;
        notifyListeners();
      },
      onError: (Object e) => debugPrint('Gagal stream kategori: $e'),
    );

    _productSub = _productRepo.watchActiveProducts().listen(
      (items) {
        _allProducts = items;
        _popularProducts = items.take(10).toList();
        _isLoading = false;
        _errorMessage = null;
        _applyFilters();
      },
      onError: (Object e) {
        _isLoading = false;
        _errorMessage = 'Gagal memuat data produk';
        debugPrint('Gagal stream produk: $e');
        notifyListeners();
      },
    );
  }

  /// Dipanggil layar lama (home/main). Stream sudah jalan di latar,
  /// fungsi ini hanya memastikan seed awal + nyala indikator awal.
  Future<void> loadAll() async {
    _adminMode = false;
    try {
      await _productRepo.seedFromLocalIfEmpty();
    } catch (e) {
      debugPrint('Seed katalog gagal (emulator mati?): $e');
    }
    if (!_isLoading) notifyListeners();
  }

  Future<void> loadAdminProducts() async {
    _adminMode = true;
    _isLoading = true;
    notifyListeners();
    await _productSub?.cancel();
    _productSub = _productRepo.watchAllProducts().listen(
      (items) {
        _allProducts = items;
        _isLoading = false;
        _applyFilters();
      },
      onError: (Object e) {
        _isLoading = false;
        _errorMessage = 'Gagal memuat produk';
        notifyListeners();
      },
    );
  }

  void searchProducts(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void filterByCategory(int? categoryId, String categoryName) {
    _selectedCategoryId = categoryId;
    _selectedCategoryName = categoryName;
    _applyFilters();
  }

  void _applyFilters() {
    List<ProductModel> result = List.from(_allProducts);

    if (_selectedCategoryId != null) {
      result =
          result.where((p) => p.categoryId == _selectedCategoryId).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result
          .where((p) => p.productName.toLowerCase().contains(q))
          .toList();
    }

    _filteredProducts = result;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategoryId = null;
    _selectedCategoryName = 'Semua';
    _filteredProducts = List.from(_allProducts);
    notifyListeners();
  }

  Future<ProductModel?> getProductById(int id) async {
    for (final p in _allProducts) {
      if (p.productId == id) return p;
    }
    return null;
  }

  Future<ProductModel?> getProductByDocId(String docId) =>
      _productRepo.getProductByDocId(docId);

  Future<bool> addProduct(ProductModel product, int initialStock) async {
    try {
      await _productRepo.createProduct(product, initialStock);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menambah produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProduct(int productId) async {
    try {
      ProductModel? target;
      for (final p in _allProducts) {
        if (p.productId == productId) target = p;
      }
      if (target?.docId != null) {
        await _productRepo.deleteProductFirestore(target!.docId!);
      }
      await _productRepo.mirrorDeleteProduct(productId);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteProductByDocId(String docId, int? productId) async {
    try {
      await _productRepo.deleteProductFirestore(docId);
      if (productId != null) {
        await _productRepo.mirrorDeleteProduct(productId);
      }
      return true;
    } catch (e) {
      _errorMessage = 'Gagal menghapus produk: $e';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateProduct(ProductModel product) async {
    try {
      await _productRepo.updateProductFirestore(product);
      await _productRepo.mirrorUpdateProduct(product);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengupdate produk';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStock(int productId, int quantity) async {
    try {
      String? docId;
      for (final p in _allProducts) {
        if (p.productId == productId) docId = p.docId;
      }
      if (docId != null) {
        await _productRepo.updateStockFirestore(docId, quantity);
      }
      await _productRepo.mirrorUpdateStock(productId, quantity);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengupdate stok';
      notifyListeners();
      return false;
    }
  }

  Future<bool> toggleProductStatus(
      int productId, String currentStatus) async {
    try {
      final newStatus = currentStatus == 'active' ? 'inactive' : 'active';
      String? docId;
      for (final p in _allProducts) {
        if (p.productId == productId) docId = p.docId;
      }
      if (docId != null) {
        await _productRepo.updateStatusFirestore(docId, newStatus);
      }
      await _productRepo.mirrorUpdateStatus(productId, newStatus);
      return true;
    } catch (e) {
      _errorMessage = 'Gagal mengubah status produk';
      notifyListeners();
      return false;
    }
  }

  @override
  void dispose() {
    _productSub?.cancel();
    _categorySub?.cancel();
    super.dispose();
  }
}
