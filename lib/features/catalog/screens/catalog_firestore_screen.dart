import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/models/product_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../products/providers/product_provider.dart';
import '../../products/widgets/product_card.dart';

/// Katalog real-time dari Cloud Firestore (Pertemuan 12).
/// Stream dibuat sekali di initState (di luar build) lalu ditampilkan
/// lewat StreamBuilder dengan empat kondisi: loading, error, kosong, data.
class CatalogFirestoreScreen extends StatefulWidget {
  const CatalogFirestoreScreen({super.key});

  @override
  State<CatalogFirestoreScreen> createState() => _CatalogFirestoreScreenState();
}

class _CatalogFirestoreScreenState extends State<CatalogFirestoreScreen> {
  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    // productStream dibuat sekali di provider (lazy), bukan di build().
    final stream = provider.productStream;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Katalog Firestore (Real-time)',
          style: TextStyle(fontFamily: 'Poppins', fontWeight: FontWeight.w600),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<ProductModel>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _stateView(
              icon: Icons.cloud_off_outlined,
              title: 'Gagal memuat data',
              message:
                  'Pastikan Firebase Emulator Suite menyala '
                  '(firebase emulators:start), lalu buka lagi halaman ini.\n\n'
                  '${snapshot.error}',
            );
          }
          if (!snapshot.hasData) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: AppColors.primary),
                  SizedBox(height: 12),
                  Text('Memuat katalog...',
                      style: TextStyle(fontFamily: 'Poppins')),
                ],
              ),
            );
          }

          final products = snapshot.data!;
          if (products.isEmpty) {
            return _stateView(
              icon: Icons.inventory_2_outlined,
              title: 'Katalog masih kosong',
              message:
                  'Belum ada produk di collection products. '
                  'Tambahkan lewat menu admin atau seed otomatis '
                  'akan mengisi dari data lokal saat loadAll().',
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
                child: Text(
                  'Total ${products.length} produk ditemukan • '
                  'berubah langsung saat data di Firestore berubah',
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.72,
                  ),
                  itemCount: products.length,
                  itemBuilder: (_, i) => ProductCard(product: products[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _stateView({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: AppColors.warning),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
