// WIB Bakery - Main Entry Point
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/database/database_helper.dart';
import 'firebase_options.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/products/providers/product_provider.dart';
import 'features/cart/providers/cart_provider.dart';
import 'features/orders/providers/order_provider.dart';
import 'features/promo/providers/promo_provider.dart';
import 'app/router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Pertemuan 11: inisialisasi Firebase WAJIB sebelum runApp().
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Pertemuan 11: arahkan ke Firebase Emulator Suite saat pengembangan
  // lokal agar praktikum jalan tanpa kuota berbayar dan data uji tidak
  // tercampur produksi. try-catch agar app tetap hidup bila emulator mati.
  //
  // ponytail: kDebugMode selalu false di web release, jadi demo HP
  // (build/web di hosting emulator) wajib build dengan
  // --dart-define=USE_EMULATOR=true. Tanpa flag itu app menembak
  // project cloud (placeholder demo) dan login pasti gagal.
  // Upgrade: hapus flag + blok ini saat pindah ke project cloud.
  const useEmulator = bool.fromEnvironment('USE_EMULATOR');
  if (kDebugMode || useEmulator) {
    try {
      // Web di HP: ikuti host asal halaman dibuka (IP LAN laptop).
      // Android Emulator: 10.0.2.2. HP fisik via `flutter run
      // --dart-define=EMULATOR_HOST=<IP-LAN>` (lihat README mobile-lan).
      const host = String.fromEnvironment('EMULATOR_HOST');
      final emulatorHost = host.isNotEmpty
          ? host
          : (kIsWeb
              ? (Uri.base.host.isNotEmpty ? Uri.base.host : '127.0.0.1')
              : '10.0.2.2');
      FirebaseFirestore.instance.useFirestoreEmulator(emulatorHost, 8080);
      await FirebaseAuth.instance.useAuthEmulator(emulatorHost, 9099);
    } catch (_) {
      // Emulator tidak jalan: lanjut ke layanan cloud apa adanya.
    }
  }

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Lock orientation to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize database (hanya mobile/desktop; web pakai Firestore)
  if (!kIsWeb) {
    try {
      await DatabaseHelper.instance.database;
    } catch (_) {
      // DB lokal gagal: app tetap jalan, fitur lokal nonaktif.
    }
  }

  runApp(const WIBBakeryApp());
}

class WIBBakeryApp extends StatelessWidget {
  const WIBBakeryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => PromoProvider()),
      ],
      child: MaterialApp(
        title: 'WIB Bakery',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,

        // ---------------------------------------------------------------
        // KONFIGURASI NAVIGASI (Pertemuan 8)
        // initialRoute : halaman pertama yang dibuka saat aplikasi jalan
        // routes       : peta nama route -> WidgetBuilder halaman statis
        // onGenerateRoute : route yang butuh argument dinamis / validasi
        // ---------------------------------------------------------------
        initialRoute: AppRouter.splash,
        routes: AppRouter.routes,
        onGenerateRoute: AppRouter.generateRoute,
      ),
    );
  }
}
