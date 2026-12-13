import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../../core/database/database_helper.dart';
import '../../../core/models/user_model.dart';

/// Autentikasi berbasis Firebase Authentication (Pertemuan 12).
/// Sesi dipantau lewat authStateChanges; profil + role dibaca dari
/// dokumen users/{uid} di Cloud Firestore. SQLite hanya cermin
/// userId integer untuk cart/orders lama.
class AuthProvider extends ChangeNotifier {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isAuthReady = false;
  String? _errorMessage;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _profileSub;

  AuthProvider({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance {
    // ponytail: stream dibuat sekali di konstruktor, bukan di build().
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthReady => _isAuthReady;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.isAdmin ?? false;
  String? get uid => _auth.currentUser?.uid;

  /// Dipakai juga sebagai StreamBuilder<User?> di akar (splash/router).
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> _onAuthChanged(User? user) async {
    await _profileSub?.cancel();
    _profileSub = null;

    if (user == null) {
      _currentUser = null;
      _isAuthReady = true;
      notifyListeners();
      return;
    }

    // Dengarkan profil agar perubahan role langsung terlihat.
    _profileSub = _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots()
        .listen((snap) async {
      final data = snap.data();
      if (data == null) {
        // Akun Auth ada tapi profil belum dibuat (mis. dibuat manual
        // di Emulator UI): buat profil customer secara default.
        final now = DateTime.now().toIso8601String();
        await snap.reference.set({
          'name': user.displayName ?? 'Pengguna',
          'email': user.email ?? '',
          'phone': null,
          'role': 'customer',
          'photo': null,
          'created_at': now,
          'updated_at': now,
        });
        return;
      }
      _currentUser = UserModel.fromFirestore(user.uid, data);

      // Cermin SQLite untuk kompatibilitas cart/orders lama.
      await _mirrorToLocal(_currentUser!);
      _isAuthReady = true;
      notifyListeners();
    }, onError: (Object e) {
      debugPrint('Gagal stream profil: $e');
      _isAuthReady = true;
      notifyListeners();
    });
  }

  Future<void> _mirrorToLocal(UserModel user) async {
    if (user.firebaseUid == null) return;
    try {
      final db = await DatabaseHelper.instance.database;
      final existing = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [user.email],
        limit: 1,
      );
      if (existing.isEmpty) {
        final id = await db.insert('users', {
          'name': user.name,
          'email': user.email,
          'phone': user.phone,
          'password': '',
          'role': user.role,
          'photo': user.photo,
          'created_at': user.createdAt,
          'updated_at': user.updatedAt,
        });
        _currentUser = user.copyWith(userId: id);
      } else {
        final localId = existing.first['user_id'] as int;
        await db.update(
          'users',
          {'role': user.role, 'name': user.name},
          where: 'user_id = ?',
          whereArgs: [localId],
        );
        _currentUser = user.copyWith(userId: localId);
      }
    } catch (e) {
      debugPrint('Cermin SQLite gagal: $e');
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      if (email.trim().isEmpty) {
        _errorMessage = 'Email tidak boleh kosong';
        _setLoading(false);
        return false;
      }
      if (password.isEmpty) {
        _errorMessage = 'Password tidak boleh kosong';
        _setLoading(false);
        return false;
      }
      await _auth.signInWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      // authStateChanges akan mengisi _currentUser + role.
      // Tunggu sebentar sampai profil siap agar navigasi role tepat.
      await _waitUntilReady();
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e);
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      _setLoading(false);
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    _setLoading(true);
    _errorMessage = null;
    try {
      if (name.trim().isEmpty) {
        _errorMessage = 'Nama lengkap tidak boleh kosong';
        _setLoading(false);
        return false;
      }
      if (email.trim().isEmpty || !email.contains('@')) {
        _errorMessage = 'Email tidak valid';
        _setLoading(false);
        return false;
      }
      if (phone.trim().isEmpty) {
        _errorMessage = 'Nomor handphone tidak boleh kosong';
        _setLoading(false);
        return false;
      }
      if (password.length < 6) {
        _errorMessage = 'Password minimal 6 karakter';
        _setLoading(false);
        return false;
      }
      if (password != confirmPassword) {
        _errorMessage = 'Password dan konfirmasi password tidak cocok';
        _setLoading(false);
        return false;
      }

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim().toLowerCase(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        _errorMessage = 'Gagal membuat akun. Coba lagi.';
        _setLoading(false);
        return false;
      }

      final now = DateTime.now().toIso8601String();
      await _firestore.collection('users').doc(user.uid).set({
        'name': name.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
        'role': 'customer',
        'photo': null,
        'created_at': now,
        'updated_at': now,
      });
      await _waitUntilReady();
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _errorMessage = _friendlyAuthError(e);
      _setLoading(false);
      return false;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan. Coba lagi.';
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _currentUser = null;
    _isAuthReady = true;
    notifyListeners();
    await _auth.signOut();
  }

  Future<void> _waitUntilReady() async {
    for (var i = 0; i < 30; i++) {
      if (_currentUser != null) return;
      await Future.delayed(const Duration(milliseconds: 100));
    }
  }

  String _friendlyAuthError(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return 'Alamat email tidak valid';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Email atau password salah';
      case 'email-already-in-use':
        return 'Email sudah digunakan';
      case 'weak-password':
        return 'Password terlalu lemah, minimal 6 karakter';
      case 'network-request-failed':
        return 'Tidak ada koneksi. Nyalakan emulator atau internet.';
      case 'operation-not-allowed':
        return 'Login email/password belum diaktifkan di Firebase.';
      default:
        return e.message ?? 'Login gagal (${e.code})';
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
