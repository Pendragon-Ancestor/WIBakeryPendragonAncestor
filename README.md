# 🥖 WIB Bakery — Aplikasi Pemesanan Roti & Kue (Flutter)

> **Proyek Mata Kuliah Pemrograman Mobile — Pertemuan 9**
> Topik: **Pengelolaan Data Asset — JSON, Model Data, dan Proses Asinkron**
> Program Studi Teknik Informatika · Universitas Esa Unggul
> Repositori: `Pendragon-Ancestor/WIBakeryPendragonAncestor`

Aplikasi mobile pemesanan roti & kue dengan dua peran pengguna (**customer** dan **admin**),
penyimpanan lokal **SQLite (offline-first)**, state management **Provider**, navigasi
terpusat berbasis **named route**, serta **katalog berbasis data JSON asset** yang dimuat
secara asinkron dengan `rootBundle` dan ditampilkan lewat `FutureBuilder`.

---

## 🚀 Cara Menjalankan Cepat (Clone Fresh / Laptop Teman)

Backend lokal memakai **Firebase Emulator Suite** — tidak butuh akun
Google, billing, maupun project cloud. Dua jalur: **browser HP**
(lewat LAN) dan **emulator Android** di laptop.

**Yang wajib terpasang (sekali saja):**

| Komponen | Versi patokan | Fungsi |
|---|---|---|
| Flutter SDK (stable) | 3.24+ (terverifikasi 3.50.0, Dart 3.14) | Build web/APK |
| Node.js LTS | 20+ (terverifikasi 26.x) | `firebase-tools` + seed Node |
| firebase-tools | 13+ (terverifikasi 15.38.1) | `firebase emulators:start` |
| Java JDK 17+ | JBR Android Studio atau JDK sistem | Emulator Suite (Firestore) |
| Python 3 | opsional | Hanya jika pakai seed `.py`; seed `.mjs` tidak butuh Python |
| Android SDK + emulator | hanya jalur emulator Android | AVD apa pun, contoh `wib_pixel` |

Pasang firebase-tools sekali: `npm install -g firebase-tools`

**Dari clone fresh ke aplikasi tampil:**

```bash
git clone https://github.com/Pendragon-Ancestor/WIBakeryPendragonAncestor.git
cd WIBakeryPendragonAncestor
flutter pub get
flutter build web --release --dart-define=USE_EMULATOR=true
```

Jalur **HP lewat browser** (laptop & HP Wi-Fi sama):

1. Double-click `MULAI_DEMO.bat` — emulator menyala, data demo ter-seed,
   URL HP dicetak (IP LAN otomatis).
2. Buka URL itu di browser HP, login:
   `fanduy@gmail.com` / `customer123` (customer) atau
   `admin@wibbakery.com` / `admin123` (admin).

Jalur **emulator Android** (laptop):

```bash
firebase emulators:start --only firestore,auth,hosting,ui   # terminal 1, biarkan terbuka
node scripts/seed_firebase_emulator.mjs                      # terminal 2
flutter emulators --launch <avd-kamu>                        # atau buat AVD di Android Studio
flutter run                                                  # debug = otomatis ke emulator (10.0.2.2)
```

Detail lengkap + troubleshooting: [§19](#19-mulai-dari-nol--cara-menjalankan-proyek-lan--presentasi).

---

## Daftar Isi

0. [🚀 Cara Menjalankan Cepat (Clone Fresh / Laptop Teman)](#-cara-menjalankan-cepat-clone-fresh--laptop-teman)
1. [Ringkasan Proyek](#1-ringkasan-proyek)
2. [Status Verifikasi (Hasil Eksekusi Nyata)](#2-status-verifikasi-hasil-eksekusi-nyata)
3. [Apa yang Baru di Pertemuan 9 (JSON, Model Data, Proses Asinkron)](#3-apa-yang-baru-di-pertemuan-9-json-model-data-proses-asinkron)
4. [Apa yang Baru di Pertemuan 8 (Navigasi Lanjutan)](#4-apa-yang-baru-di-pertemuan-8-navigasi-lanjutan)
5. [Peta Route Lengkap](#5-peta-route-lengkap)
6. [Diagram Alur Navigasi](#6-diagram-alur-navigasi)
7. [Arsitektur & Struktur Folder](#7-arsitektur--struktur-folder)
8. [Fitur Aplikasi](#8-fitur-aplikasi)
9. [Basis Data (SQLite)](#9-basis-data-sqlite)
10. [State Management & Model Data](#10-state-management--model-data)
11. [Spesifikasi Menjalankan Proyek](#11-spesifikasi-menjalankan-proyek)
12. [Akun Demo](#12-akun-demo)
13. [Catatan Teknis & Known Issues](#13-catatan-teknis--known-issues)
14. [Troubleshooting](#14-troubleshooting)
15. [Checklist Rubrik & Skenario Uji](#15-checklist-rubrik--skenario-uji)
17. [Pertemuan 11 — Firebase & Firestore](#17-pertemuan-11--integrasi-firebase--cloud-firestore)
18. [Pertemuan 12 — Auth, Security Rules & Hosting](#18-pertemuan-12--autentikasi-firebase-security-rules--hosting)
19. [Mulai dari Nol — Cara Menjalankan Proyek (LAN / Presentasi)](#19-mulai-dari-nol--cara-menjalankan-proyek-lan--presentasi)

---

## 1. Ringkasan Proyek

| Item | Keterangan |
|---|---|
| Nama aplikasi | **WIB Bakery** (`wib_bakery`) |
| Versi | `1.0.0+1` |
| Jenis | Aplikasi mobile e-commerce makanan (roti, kue, pastry, minuman) |
| Framework | Flutter (Material 3) |
| Bahasa | Dart |
| State management | `provider` (ChangeNotifier) |
| Basis data | SQLite lokal via `sqflite` — **tanpa backend/API**, sepenuhnya offline |
| Autentikasi | Login lokal, password di-hash **SHA-256** (`crypto`) |
| Peran pengguna | `customer` dan `admin` (satu tabel `users`, kolom `role`) |
| Navigasi | **Named route terpusat** (`AppRouter`) + `BottomNavigationBar` + `Drawer` |
| Platform terkonfigurasi | Android (folder `android/`) + Web (folder `web/`, belum fungsional) |

### Skala kode

| Metrik | Jumlah |
|---|---|
| File Dart di `lib/` | **43 file** |
| Total baris kode Dart | **± 11.146 baris** |
| Layar | 14 file `*_screen.dart` + 4 tab admin = **18 halaman** |
| Provider | 5 (`Auth`, `Product`, `Cart`, `Order`, `Promo`) |
| Model | 8 (`User`, `Product`, `ProductJsonModel`, `Cart`, `Order`, `Promo`, `Address`, `Category`) |
| Repository | 3 (`User`, `Product`, `Order` — sisanya query langsung di provider) |
| Tabel database | **15 tabel** |
| Named route | **10 route** (9 statis + 1 dinamis) |
| Aset | 10 JPG (± 770 KB) + **1 dataset JSON** (`assets/data/products.json`, 8 item) |
| Platform | **Android** (utama) + **Web** (hasil *generate*, belum fungsional — `sqflite` tidak mendukung web) |

---

## 2. Status Verifikasi (Hasil Eksekusi Nyata)

Semua angka di bawah adalah hasil menjalankan perintah pada mesin pengembang
(Windows 11, Flutter 3.50.0 stable, Dart 3.14.0), **bukan estimasi**.

| Pemeriksaan | Perintah | Hasil |
|---|---|---|
| Analisis statis | `flutter analyze` | **0 error**, 3 *warning*, 136 *info* (139 temuan; mayoritas API deprecated di Flutter 3.50) |
| Widget test | `flutter test` | **1 test lulus** (`WIB Bakery App smoke test`) |
| Build Android | `flutter build apk --debug` | **Sukses** (`√ Built`, ± 38 detik pada build inkremental setelah perubahan aset) → `build/app/outputs/flutter-apk/app-debug.apk` (debug) |
| Uji jalan di perangkat | `adb install -r` + emulator **Pixel 10 Pro** (Android API 37) | **Sukses** — halaman `/catalog-json` menampilkan **"Total 8 produk ditemukan"**; 5 screenshot terlampir di [`docs/screenshots/`](docs/screenshots/) |
| Dependensi | `flutter pub get` | Resolve normal, `pubspec.lock` tersedia |
| Toolchain | `flutter doctor` | Android SDK 36.0.0 ✔, Chrome ✔, Visual Studio ✖ (tidak diperlukan) |

> Catatan: `flutter doctor` memberi peringatan `cmdline-tools component is missing` dan
> `Android license status unknown`. Build tetap berhasil, tetapi sebaiknya jalankan
> `flutter doctor --android-licenses` bila muncul error lisensi saat build di mesin lain.

---

## 3. Apa yang Baru di Pertemuan 9 (JSON, Model Data, Proses Asinkron)

Pertemuan 9 memindahkan **sumber data katalog** keluar dari kode tampilan. Halaman baru
`/catalog-json` membaca dataset dari berkas JSON di folder asset, mengurainya menjadi objek
Dart bertipe jelas, lalu menampilkannya lewat `FutureBuilder` yang menangani empat kondisi:
memuat, berhasil, kosong, dan gagal.

Empat lapisan yang terlibat:

```
Lapisan tampilan    CatalogJsonScreen  +  FutureBuilder
Lapisan state       initState()  →  _productsFuture = _loadProductsFromAsset()
Lapisan akses data  rootBundle.loadString()  +  json.decode()
Lapisan sumber      assets/data/products.json  (terdaftar di pubspec.yaml)
         ↕ model    ProductJsonModel.fromJson / toJson   →   ProductListJson
```

Halaman ini **berdiri sendiri**: tidak memakai `ProductProvider` maupun tabel SQLite,
sehingga cocok sebagai demonstrasi pemisahan data dari tampilan. Data produk yang dipakai
fitur lain (Menu Bakery, keranjang, admin) tetap berasal dari SQLite.

### 3.1 Ringkasan perubahan per file

| File | Status | Isi perubahan |
|---|---|---|
| `assets/data/products.json` | **BARU** (84 baris) | Dataset katalog: 1 kunci `data` berisi **8 item**, tiap item punya 8 atribut seragam |
| `lib/core/models/product_json_model.dart` | **BARU** (91 baris) | `ProductJsonModel` (8 field `final`, `fromJson`, `toJson`, getter `formattedPrice` & `ratingStars`) + pembungkus `ProductListJson` |
| `lib/features/catalog/screens/catalog_json_screen.dart` | **BARU** (519 baris) | `StatefulWidget`: future dibuat di `initState`, `rootBundle.loadString` + `json.decode`, `FutureBuilder` 4 kondisi, kartu produk, *bottom sheet* detail |
| `pubspec.yaml` | Diubah | Menambahkan `assets/data/products.json` pada bagian `flutter: assets:` |
| `lib/app/router.dart` | Diubah | Konstanta `catalogJson = '/catalog-json'` + entri `catalogJson: (_) => const CatalogJsonScreen()` pada peta `routes` |
| `lib/core/widgets/app_drawer.dart` | Diubah | Menu baru **"Katalog JSON (Tugas P9)"** (`Icons.inventory_outlined`) |
| `web/` | **BARU** (platform) | Hasil `flutter create --platforms=web .`; aplikasi belum bisa jalan di web karena `sqflite` butuh adapter |

### 3.2 Format dataset JSON

Berkas memakai **JSON berlapis**: satu kunci `data` berisi daftar objek produk. Semua item
memiliki atribut yang sama, dan penamaan kunci ditulis huruf kecil agar identik dengan
properti model Dart (perbedaan penulisan akan membuat nilai terbaca `null`).

```json
{
  "data": [
    {
      "id": 1,
      "name": "Almond Croissant",
      "description": "Croissant renyah dengan isian almond cream dan taburan almond slice panggang",
      "price": 25000,
      "image": "assets/images/almond_croissant.jpg",
      "category": "Pastry",
      "rating": 4.8,
      "sold": 145
    }
  ]
}
```

| Atribut | Tipe JSON | Tipe Dart | Keterangan |
|---|---|---|---|
| `id` | number | `int` | Identitas unik produk |
| `name` | string | `String` | Nama produk |
| `description` | string | `String` | Deskripsi singkat |
| `price` | number | `double` | Harga satuan (rupiah) |
| `image` | string | `String` | Path gambar di `assets/images/` |
| `category` | string | `String` | Roti · Kue · Pastry · Minuman |
| `rating` | number | `double` | Nilai ulasan 0–5 |
| `sold` | number | `int` | Jumlah unit terjual |

Delapan item pada dataset: Almond Croissant (25.000), Sourdough Bread (35.000),
Cinnamon Roll (20.000), Brownies Cokelat (30.000), Roti Sisir Mentega (18.000),
Kue Lumpur (15.000), Matcha Latte (28.000), Kopi Susu Gula Aren (22.000).

Pendaftaran aset pada `pubspec.yaml` — indentasi YAML harus tepat, kalau tidak berkas
tidak ikut ter-*bundle*:

```yaml
flutter:
  uses-material-design: true

  assets:
    - assets/images/
    - assets/icons/
    - assets/data/products.json
```

### 3.3 Model data Dart (`fromJson` & `toJson`)

Hasil `json.decode` berupa `Map<String, dynamic>` tanpa jaminan tipe, sehingga kesalahan
nama kunci baru ketahuan saat *runtime*. Kelas model mengubahnya menjadi objek bertipe jelas:

```dart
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
    required this.id, required this.name, required this.description,
    required this.price, required this.image, required this.category,
    required this.rating, required this.sold,
  });

  factory ProductJsonModel.fromJson(Map<String, dynamic> json) {
    return ProductJsonModel(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),   // JSON int tetap aman
      image: json['image'] as String,
      category: json['category'] as String,
      rating: (json['rating'] as num).toDouble(),
      sold: json['sold'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id, 'name': name, 'description': description, 'price': price,
        'image': image, 'category': category, 'rating': rating, 'sold': sold,
      };
}
```

Karena JSON berbentuk berlapis, daftar item dibungkus kelas koleksi:

```dart
class ProductListJson {
  final List<ProductJsonModel> data;
  const ProductListJson({required this.data});

  factory ProductListJson.fromJson(Map<String, dynamic> json) {
    final dataList = json['data'] as List;
    return ProductListJson(
      data: dataList
          .map((item) => ProductJsonModel.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'data': data.map((product) => product.toJson()).toList(),
      };
}
```

### 3.4 Pemuatan asinkron dengan `rootBundle`

Future dibuat **satu kali di `initState`**, bukan di `build()`. Kalau diletakkan di `build`,
setiap pembangunan ulang antarmuka akan memicu pembacaan berkas lagi.

```dart
class _CatalogJsonScreenState extends State<CatalogJsonScreen> {
  late Future<List<ProductJsonModel>> _productsFuture;

  @override
  void initState() {
    super.initState();
    _productsFuture = _loadProductsFromAsset();
  }

  Future<List<ProductJsonModel>> _loadProductsFromAsset() async {
    try {
      final String jsonString =
          await rootBundle.loadString('assets/data/products.json');
      final Map<String, dynamic> jsonData = json.decode(jsonString);
      return ProductListJson.fromJson(jsonData).data;
    } catch (e) {
      throw Exception('Gagal memuat data produk: $e');
    }
  }
```

`async` membuat fungsi mengembalikan `Future`, `await` menangguhkan eksekusi di dalam fungsi
tanpa memblokir utas antarmuka, dan `try/catch` menerjemahkan kegagalan baca berkas menjadi
`Exception` yang nanti ditangkap `FutureBuilder`.

### 3.5 `FutureBuilder` dan empat kondisi

```dart
body: FutureBuilder<List<ProductJsonModel>>(
  future: _productsFuture,
  builder: (context, snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return _buildLoadingState();                                  // memuat
    }
    if (snapshot.hasError) {
      return _buildErrorState(snapshot.error.toString());            // gagal
    }
    if (!snapshot.hasData || snapshot.data!.isEmpty) {
      return _buildEmptyState();                                     // kosong
    }
    return _buildSuccessState(snapshot.data!);                       // berhasil
  },
),
```

| Kondisi | Pemicu | Yang tampil |
|---|---|---|
| **Memuat** | `connectionState == waiting` | `CircularProgressIndicator`, teks "Memuat data produk...", keterangan `rootBundle.loadString()` |
| **Berhasil** | snapshot punya data & tidak kosong | Panel "Data berhasil dimuat dari JSON — Total 8 produk ditemukan" + `ListView.builder` kartu produk |
| **Kosong** | data tersedia tetapi daftar kosong | Ikon kotak kosong, judul "Data Produk Kosong", keterangan pendukung |
| **Gagal** | `snapshot.hasError` | Ikon peringatan, "Gagal Memuat Data", pesan `Exception`, tombol **Coba Lagi** (`setState` membuat future baru) |

Kartu produk memakai `Image.asset(product.image, errorBuilder: ...)` sehingga gambar yang
hilang menampilkan ikon pengganti, bukan kotak merah. Tap kartu membuka *bottom sheet*
berisi nama, deskripsi, harga, rating, dan jumlah terjual.

### 3.6 Hasil pengujian & bukti tangkapan layar

| # | Skenario | Perlakuan | Hasil |
|---|---|---|---|
| 1 | Navigasi ke halaman katalog | Drawer → "Katalog JSON (Tugas P9)" | ✅ `/catalog-json` terbuka |
| 2 | Kondisi memuat | Amati layar segera setelah halaman dibuka | ✅ Indikator pemuatan tampil |
| 3 | Kondisi berhasil | Tunggu pemuatan selesai | ✅ "Total 8 produk ditemukan" + daftar produk |
| 4 | Kondisi kosong | Isi `products.json` dengan `{"data": []}` lalu build ulang | ✅ "Data Produk Kosong" tampil |
| 5 | Kondisi gagal | Ubah path asset menjadi berkas yang tidak ada | ✅ "Gagal Memuat Data" + tombol Coba Lagi |

Skenario 4 dan 5 adalah **simulasi sengaja**: dataset dikosongkan dan nama berkas asset
diubah, lalu keduanya dikembalikan seperti semula setelah pengujian.

| Menu drawer | Kondisi memuat |
|---|---|
| ![Menu Katalog JSON](docs/screenshots/01_menu_katalog_json.png) | ![Kondisi memuat](docs/screenshots/02_loading.png) |

| Kondisi berhasil | Kondisi kosong | Kondisi gagal |
|---|---|---|
| ![Berhasil](docs/screenshots/03_success.png) | ![Kosong](docs/screenshots/04_empty.png) | ![Gagal](docs/screenshots/05_error.png) |

### 3.7 Pemenuhan rubrik Pertemuan 9

| Komponen | Bobot | Bukti |
|---|---|---|
| Struktur JSON | 20% | [3.2](#32-format-dataset-json) + `assets/data/products.json` (8 item, atribut seragam) |
| Model data (`fromJson` & `toJson`) | 25% | [3.3](#33-model-data-dart-fromjson--tojson) + `lib/core/models/product_json_model.dart` |
| Pemuatan asinkron | 25% | [3.4](#34-pemuatan-asinkron-dengan-rootbundle) — `rootBundle` + `async/await` di `initState` |
| Penanganan kondisi | 15% | [3.5](#35-futurebuilder-dan-empat-kondisi) + screenshot 2–5 |
| Dokumentasi | 15% | Bagian 3 ini + `docs/screenshots/` |

### 3.8 Catatan jujur tentang implementasi ini

1. **Ada jeda buatan 1 detik** (`await Future.delayed(const Duration(seconds: 1))`) di
   `_loadProductsFromAsset()` supaya kondisi *loading* terlihat pada perangkat cepat.
   Ini **bukan** bagian logika bisnis — hapus baris tersebut untuk penggunaan nyata.
2. **Pengambilan data dari API remote (`http`) belum diimplementasikan** karena tidak
   termasuk ketentuan tugas Pertemuan 9 (tugas hanya mensyaratkan asset JSON lokal).
   Pola pemeriksaan kode status HTTP (200/400/500) belum diterapkan.
3. Sumber data katalog (JSON) dan sumber data produk fitur lain (SQLite) **masih terpisah**,
   sehingga daftar produk di Menu Bakery bisa berbeda dengan daftar di halaman katalog.

---

## 4. Apa yang Baru di Pertemuan 8 (Navigasi Lanjutan)

Versi ini adalah **lapisan navigasi lanjutan** di atas aplikasi katalog yang sudah ada.
Perlu dicatat: `AppRouter` **sudah ada** sejak Pertemuan 7 (8 route, transisi *fade*, dan
`ProductCard` sudah memakai `pushNamed`). Jadi "baru" di versi ini bukan named route itu
sendiri, melainkan **penyempurnaan + penambahan**: route `/about`, `Drawer` global,
peta `routes`, dan penggantian *cast* paksa menjadi pemeriksaan tipe dengan halaman error.

### 4.1 Ringkasan perubahan per file

| File | Status | Isi perubahan |
|---|---|---|
| `lib/app/router.dart` | **Diperluas** (+131 baris) | Route baru `/about`; peta `routes` (`Map<String, WidgetBuilder>`) untuk 8 halaman statis; `productDetail` tidak lagi memakai *cast* paksa; `order-detail` divalidasi `arguments is int`; `_buildRoute` menerima `WidgetBuilder`; kelas baru `_RouteErrorScreen` |
| `lib/core/widgets/app_drawer.dart` | **BARU** (file untracked) | `AppDrawer`: header profil bergradien, 4 menu tab, menu "Tentang Aplikasi", tombol keluar |
| `lib/features/about/screens/about_screen.dart` | **BARU** (folder untracked) | `AboutScreen`: deskripsi aplikasi, 4 fitur utama, 5 baris info pengembang, tombol kembali & muat ulang |
| `lib/main.dart` | Diubah | `MaterialApp` memakai `initialRoute`, `routes: AppRouter.routes`, `onGenerateRoute: AppRouter.generateRoute` |
| `lib/features/home/screens/main_screen.dart` | Diubah (+45 baris) | `GlobalKey<ScaffoldState>`, `drawer: AppDrawer(...)`, `IndexedStack`, callback `onOpenDrawer` ke 4 tab, badge jumlah keranjang |
| `lib/features/home/screens/home_screen.dart` | Diubah | Tombol hamburger (`Icons.menu`) + parameter `onOpenDrawer`, produk diklik → `pushNamed(productDetail, arguments: product)` |
| `lib/features/products/screens/menu_screen.dart` | Diubah | Tombol hamburger + `onOpenDrawer`, grid produk memakai `ProductCard` berbasis named route |
| `lib/features/cart/screens/cart_screen.dart` | Diubah | Tombol hamburger, "Pesan Sekarang" → `pushNamed(checkout)` |
| `lib/features/orders/screens/order_status_screen.dart` | Diubah | Tombol hamburger, kartu pesanan → `pushNamed(orderDetail, arguments: order.orderId)` |
| `lib/features/products/screens/product_detail_screen.dart` | Diubah (+105 baris) | Membaca `ProductModel` dari `arguments` lewat `_resolveProduct()` (fallback ke konstruktor), validasi tipe, layar `_ProductArgumentErrorScreen` ("Data produk tidak tersedia" + tombol "Kembali ke Beranda" via `pushNamedAndRemoveUntil`), AppBar bergaya *collapsing* berjudul "Detail Produk" |
| `android/settings.gradle.kts` | Diubah | AGP `9.1.0` → `9.1.1` (Gradle 9.3.1, Kotlin 2.4.0) |
| `pubspec.lock` | Diubah | Penyesuaian versi dependensi hasil `pub get` |

### 4.2 `AppRouter` — satu sumber kebenaran untuk navigasi

Seluruh nama halaman berada di satu kelas sebagai konstanta `static const`, sehingga tidak
ada *magic string* yang tersebar. Di Pertemuan 8 `AppRouter` bertambah dari 8 → **9 route**,
lalu di Pertemuan 9 menjadi **10 route** dengan masuknya `/catalog-json`.

```dart
class AppRouter {
  static const String splash        = '/';
  static const String login         = '/login';
  static const String register      = '/register';
  static const String home          = '/home';
  static const String adminHome     = '/admin-home';
  static const String productDetail = '/product-detail';
  static const String checkout      = '/checkout';
  static const String orderDetail   = '/order-detail';
  static const String about         = '/about';   // ★ baru
```

Tiga mekanisme dipakai bersama:

1. **`routes`** — getter `Map<String, WidgetBuilder>` untuk **8 halaman statis**
   (`splash`, `login`, `register`, `home`, `adminHome`, `checkout`, `productDetail`, `about`).
   Dipasang di `MaterialApp.routes`, sehingga Flutter membangun halaman langsung dari nama route.
   `productDetail` didaftarkan sebagai `const ProductDetailScreen()` **tanpa argumen konstruktor** —
   data produk dikirim lewat `arguments` dan dibaca sendiri oleh halaman tujuan.
2. **`generateRoute`** — `onGenerateRoute` untuk route yang **butuh validasi argumen**
   (`/order-detail`). Argumen diperiksa dengan `arguments is int`; jika salah tipe,
   pengguna tidak mendapat *crash* melainkan layar error yang ramah.
   Ini menggantikan pola lama `settings.arguments as int` / `as ProductModel` yang
   melempar `TypeError` saat argumen kosong.
3. **`_buildRoute`** — pembungkus `PageRouteBuilder` dengan `FadeTransition`
   (`Curves.easeInOut`, 250 ms). Sejak versi ini parameter pertama `_buildRoute` berupa
   `WidgetBuilder`, bukan `Widget` jadi, sehingga halaman dibangun *lazy* saat transisi dimulai.

```dart
static Route<dynamic> generateRoute(RouteSettings settings) {
  switch (settings.name) {
    case orderDetail:
      final arguments = settings.arguments;
      if (arguments is int) {
        return _buildRoute((_) => OrderDetailScreen(orderId: arguments), settings);
      }
      return _buildRoute(
        (_) => const _RouteErrorScreen(
          title: 'Data pesanan tidak ditemukan',
          message: 'Route /order-detail membutuhkan argument berupa int (orderId).',
        ),
        settings,
      );
    default:
      return _buildRoute(
        (_) => _RouteErrorScreen(
          title: 'Halaman tidak ditemukan',
          message: 'Route "${settings.name}" belum terdaftar pada AppRouter.',
        ),
        settings,
      );
  }
}
```

**Halaman error route** (`_RouteErrorScreen`) menampilkan ikon peringatan, pesan, dan tombol
**"Kembali ke Beranda"** (`pushReplacementNamed(home)`) supaya pengguna tidak terjebak di layar kosong.
Ini adalah penerapan prinsip *defensive navigation*.

### 4.3 `main.dart` — pendaftaran route di `MaterialApp`

Perubahan di `main.dart` kecil tetapi menentukan: satu baris `routes: AppRouter.routes`
ditambahkan agar peta route statis aktif. `initialRoute` dan `onGenerateRoute` sudah ada
sejak sebelumnya.

```dart
child: MaterialApp(
  title: 'WIB Bakery',
  debugShowCheckedModeBanner: false,
  theme: AppTheme.lightTheme,

  // KONFIGURASI NAVIGASI (Pertemuan 8)
  // initialRoute    : halaman pertama yang dibuka saat aplikasi jalan
  // routes          : peta nama route -> WidgetBuilder halaman statis
  // onGenerateRoute : route yang butuh argument dinamis / validasi
  initialRoute: AppRouter.splash,
  routes: AppRouter.routes,              // ★ baru
  onGenerateRoute: AppRouter.generateRoute,
),
```

Sebelum `runApp`, `main()` melakukan tiga hal: mengatur *status bar* transparan,
mengunci orientasi ke *portrait*, dan `await DatabaseHelper.instance.database`
agar skema + seed SQLite siap sebelum UI pertama tampil.

`initialRoute: '/'` membuat aplikasi **selalu mulai dari SplashScreen**, lalu Splash yang
menentukan tujuan berdasarkan sesi dan peran pengguna.

### 4.4 `AppDrawer` — menu navigasi tersembunyi

Drawer hanya ada **satu**, yaitu milik `Scaffold` di `MainScreen` (bukan milik tiap tab).
Isi drawer:

| Bagian | Isi |
|---|---|
| Header (`DrawerHeader`) | Gradien cokelat `#3D2B1F → #8B5E3C`, `CircleAvatar` berisi inisial nama (fallback `W`), nama pengguna (fallback "WIB Bakery"), email (fallback "Belum masuk") |
| Menu tab | Beranda · Menu Bakery · Keranjang · Status Pesanan — sinkron dengan `currentIndex` bottom navigation |
| Menu route | **Tentang Aplikasi** → `_goToRoute(context, AppRouter.about)` |
| Aksi | **Keluar** (ikon & teks `AppColors.error`) → `logout()` lalu `pushReplacementNamed('/login')` |
| Footer | Teks "WIB Bakery v1.0.0" |

Detail penting:

- `_closeDrawer()` memanggil `Navigator.pop(context)` **lebih dulu** di `_goToTab()`,
  supaya drawer tidak tertinggal terbuka di atas halaman baru.
- `_goToRoute()` juga menutup drawer sebelum `pushNamed`, sehingga tombol *back*
  dari halaman Tentang kembali ke tab yang sedang aktif (bukan menampilkan drawer).
- `_DrawerItem` menandai item aktif dengan `selected: true`, `selectedTileColor`
  `AppColors.primary` @ 8% opasitas, ikon & teks berwarna `primary`, dan `fontWeight.w700`.
- `_selectTab()` di `MainScreen` mengabaikan tap pada tab yang sama (`if (index == _currentIndex) return;`)
  sehingga tidak ada `setState` sia-sia.
- Logout di drawer **tanpa dialog konfirmasi** (langsung `await logout()` lalu pindah ke `/login`) —
  berbeda dari tombol keluar di Dashboard admin yang memakai dialog konfirmasi.

### 4.5 `MainScreen` — dua pola navigasi tingkat aplikasi

```dart
Scaffold(
  key: _scaffoldKey,                    // GlobalKey<ScaffoldState>
  drawer: AppDrawer(currentIndex: _currentIndex, onSelectTab: _selectTab),
  body: IndexedStack(index: _currentIndex, children: screens),
  bottomNavigationBar: BottomNavigationBar(...),  // 4 item
)
```

- **Pola 1 — Drawer**: menu tambahan (termasuk Tentang Aplikasi) yang bisa dibuka dari
  tombol hamburger di AppBar tiap tab.
- **Pola 2 — BottomNavigationBar**: 4 menu utama dengan **ikon + label teks**
  (Beranda, Menu, Keranjang, Status), ikon `activeIcon` terisi saat terpilih.
  Item Keranjang memakai `Consumer<CartProvider>` untuk menampilkan **badge jumlah item**
  (`itemCount`), dan badge menampilkan **"9+"** bila jumlahnya lebih dari 9.
- `IndexedStack` dipakai agar **state tiap tab tidak hilang** saat berpindah
  (posisi scroll, hasil pencarian, isi keranjang tetap terjaga).
- `GlobalKey<ScaffoldState>` diperlukan karena tombol hamburger berada di `AppBar`
  milik **screen anak** (Home/Menu/Cart/OrderStatus), sedangkan `Drawer` berada di
  `Scaffold` milik **MainScreen**. Callback `onOpenDrawer` meneruskan aksi
  `_scaffoldKey.currentState?.openDrawer()` ke bawah.

### 4.6 Pengiriman data antarhalaman

| Pola | Dipakai pada | Cara |
|---|---|---|
| **Named route + `arguments`** | Produk → Detail Produk | `Navigator.pushNamed(context, AppRouter.productDetail, arguments: product)` lalu dibaca `ModalRoute.of(context)?.settings.arguments` |
| **Named route + `arguments` (divalidasi)** | Status Pesanan / Admin Pesanan → Detail Pesanan | `arguments: order.orderId` (`int`), divalidasi di `generateRoute` |
| **Constructor** | `ProductDetailScreen(product: ...)` | Tetap didukung sebagai alternatif (berguna untuk *preview*/testing) |
| **Route error** | Argumen kosong/salah tipe | Layar `_ProductArgumentErrorScreen` / `_RouteErrorScreen`, bukan *crash* |

`ProductDetailScreen` melakukan pemeriksaan tipe secara eksplisit:

```dart
ProductModel? _resolveProduct(BuildContext context) {
  if (product != null) return product;                       // via konstruktor
  final arguments = ModalRoute.of(context)?.settings.arguments;
  if (arguments is ProductModel) return arguments;           // via named route
  return null;                                               // argumen tidak valid
}
```

### 4.7 `AboutScreen` — halaman "Tentang Aplikasi"

Konten halaman `/about` (widget `ListView` dengan tiga kartu):

- **Identitas**: kotak ikon `Icons.bakery_dining` 96×96 di atas, teks "WIB Bakery",
  dan "Versi 1.0.0 (build 1)" — dari konstanta `static const String appVersion = '1.0.0 (build 1)'`.
- **Kartu "Deskripsi Aplikasi"**: penjelasan aplikasi pemesanan roti & kue berbasis Flutter
  (katalog, keranjang, checkout, pelacakan status, penyimpanan lokal SQLite).
- **Kartu "Fitur Utama"** — 4 baris ikon + teks:
  1. Katalog produk dengan filter kategori dan pencarian
  2. Keranjang belanja dengan pengaturan jumlah & catatan
  3. Checkout, kode promo, dan riwayat pesanan
  4. Navigasi named route, bottom navigation, dan drawer
- **Kartu "Informasi Pengembang"** — 5 baris label/nilai: Mata Kuliah *Pemrograman Mobile*,
  Pertemuan *Pertemuan 8 - Navigasi Lanjutan*, Program Studi *Teknik Informatika*,
  Institusi *Universitas Esa Unggul*, Teknologi *Flutter, Dart, Provider, SQLite*.
- **Dua aksi navigasi berbeda**:
  - `OutlinedButton.icon` **"Kembali ke Beranda"** → `Navigator.pop(context)` (kembali ke tab asal).
  - `TextButton` **"Muat Ulang Menu Utama"** → `Navigator.pushNamedAndRemoveUntil(context, AppRouter.home, (route) => false)`
    (membersihkan seluruh tumpukan navigasi lalu membuka `/home`).

### 4.8 Perubahan pola navigasi (sebelum → sesudah)

| Interaksi | Sebelum (Pertemuan 7) | Sesudah (Pertemuan 8) |
|---|---|---|
| Detail produk | `generateRoute` melakukan `settings.arguments as ProductModel` lalu `ProductDetailScreen(product: ...)` | `productDetail` masuk peta `routes`; halaman membaca `arguments` sendiri dan memvalidasi tipe (`arguments is ProductModel`) |
| Detail pesanan | `settings.arguments as int` (melempar `TypeError` bila kosong) | `arguments is int` + `_RouteErrorScreen` bila tidak valid |
| Menu tambahan | Tidak ada | **Drawer** global (`AppDrawer`) di `MainScreen` |
| Tombol hamburger | Tidak ada di AppBar tab | Ada di Beranda, Menu, Keranjang, Status (via `onOpenDrawer`) |
| Halaman Tentang | Tidak ada | `/about` (`AboutScreen`) |
| Route tidak dikenal | `Text('Route not found: ...')` polos di tengah layar | `_RouteErrorScreen`: ikon, pesan, dan tombol "Kembali ke Beranda" |
| Halaman detail tanpa argumen | `TypeError` / layar rusak | `_ProductArgumentErrorScreen` dengan penjelasan + tombol kembali |
| Sumber halaman | Seluruhnya lewat `onGenerateRoute` | 8 halaman statis lewat `MaterialApp.routes`, 1 route dinamis lewat `onGenerateRoute` |
| Transisi halaman | Fade 250 ms untuk semua route | Fade 250 ms untuk route yang lewat `generateRoute` (`/order-detail` + halaman error); halaman pada peta `routes` memakai transisi default platform (`MaterialPageRoute`) |

---

## 5. Peta Route Lengkap

| No | Nama route | Konstanta | Widget | Argumen | Dibuka dari |
|---|---|---|---|---|---|
| 1 | `/` | `AppRouter.splash` | `SplashScreen` | – | `initialRoute` aplikasi |
| 2 | `/login` | `AppRouter.login` | `LoginScreen` | – | Splash (belum login), Drawer "Keluar", logout admin |
| 3 | `/register` | `AppRouter.register` | `RegisterScreen` | – | Link "Daftar" di halaman login |
| 4 | `/home` | `AppRouter.home` | `MainScreen` | – | Splash (customer), login, register, setelah checkout, AboutScreen, route error |
| 5 | `/admin-home` | `AppRouter.adminHome` | `AdminMainScreen` | – | Splash & login (role `admin`) |
| 6 | `/product-detail` | `AppRouter.productDetail` | `ProductDetailScreen` | **`ProductModel`** | Kartu produk di Beranda & Menu Bakery |
| 7 | `/checkout` | `AppRouter.checkout` | `CheckoutScreen` | – | Tombol "Pesan Sekarang" di Keranjang |
| 8 | `/order-detail` | `AppRouter.orderDetail` | `OrderDetailScreen` | **`int` orderId** | Kartu pesanan di Status Pesanan & tab Pesanan admin |
| 9 | `/about` | `AppRouter.about` | `AboutScreen` | – | Drawer → "Tentang Aplikasi" |
| 10 | `/catalog-json` | `AppRouter.catalogJson` | `CatalogJsonScreen` | – | Drawer → **"Katalog JSON (Tugas P9)"** |

**Cara menambah route baru** (misal `/profile`):

1. Tambahkan konstanta di `AppRouter`: `static const String profile = '/profile';`
2. Daftarkan builder di `AppRouter.routes` → `profile: (_) => const ProfileScreen(),`
3. Bila butuh argumen bertipe, tambahkan `case profile:` di `generateRoute` + validasi tipe.
4. Panggil `Navigator.pushNamed(context, AppRouter.profile)` — jangan menulis string mentah.

---

## 6. Diagram Alur Navigasi

```
                         ┌──────────────────┐
                         │   SplashScreen   │  initialRoute: '/'
                         │   (2 detik)      │
                         └────────┬─────────┘
                    sudah login? │ belum login
              ┌──────────────────┴──────────────────┐
     role=admin                  role=customer      │
              │                       │             ▼
              ▼                       ▼      ┌─────────────┐
   ┌──────────────────┐      ┌──────────────┐ │ LoginScreen │◄──┐
   │ AdminMainScreen  │      │  MainScreen  │ └──────┬──────┘   │
   │  /admin-home     │      │    /home     │        │ Daftar   │
   │                  │      │              │        ▼          │
   │ Tab:             │      │ Drawer ◄─────┼──► ┌────────────┐ │
   │ 1 Dashboard      │      │ BottomNav:   │    │ Register   │ │
   │ 2 Pesanan        │      │  Beranda     │    │ /register  │ │
   │ 3 Produk & Stok  │      │  Menu        │    └─────┬──────┘ │
   │ 4 Promo          │      │  Keranjang   │          │        │
   └────────┬─────────┘      │  Status      │          │        │
            │                └───┬───┬───┬──┘          │        │
            │                    │   │   │             │        │
            │        ┌───────────┘   │   └──────────┐  │        │
            │        ▼               ▼              ▼  │        │
            │  ┌──────────────┐ ┌──────────┐ ┌────────────────┐│
            │  │ProductDetail │ │ Checkout │ │ OrderStatusTab ││
            │  │/product-     │ │/checkout │ │ (tab)          ││
            │  │  detail      │ └────┬─────┘ └───────┬────────┘│
            │  │arg: Product  │      │ sukses        │ tap kartu│
            │  └──────────────┘      │               ▼         │
            │                        │        ┌─────────────┐  │
            │  ┌─────────────────────┘        │OrderDetail  │  │
            │  │  pushNamedAndRemoveUntil     │/order-detail│  │
            │  ▼  (home)                     │arg: int     │  │
            │ ┌──────────┐                   └─────────────┘  │
            └►│ /home    │                                    │
              └──────────┘                                    │
                                                              │
   Drawer (semua tab) ──► /about ──► "Kembali"/"Muat Ulang" ───┘
   Drawer (semua tab) ──► Keluar ──► /login (tanpa konfirmasi) ────┘
   Admin Dashboard ─────► Keluar ──► dialog konfirmasi ──► /login
```

---

## 7. Arsitektur & Struktur Folder

Pola: **feature-first** (folder per fitur) dengan lapisan `screens → providers → repositories → database`.

```
assets/
└── data/
    └── products.json             # ★ BARU — dataset katalog 8 item (JSON asset)

lib/
├── main.dart                     # Bootstrap: MultiProvider + MaterialApp + AppRouter
├── app/
│   └── router.dart               # ★ diperluas — AppRouter: konstanta, routes, generateRoute, error screen
├── core/
│   ├── database/
│   │   └── database_helper.dart  # Skema 15 tabel, seed data, hashing SHA-256, singleton
│   ├── models/                   # 8 model data (7 toMap/fromMap + 1 JSON)
│   │   ├── user_model.dart       ├── product_model.dart   ├── cart_model.dart
│   │   ├── order_model.dart      ├── promo_model.dart     ├── address_model.dart
│   │   ├── category_model.dart   └── product_json_model.dart  # ★ BARU — fromJson/toJson
│   ├── theme/
│   │   ├── app_colors.dart       # Palet warna (primary #D4823A, status, dsb.)
│   │   └── app_theme.dart        # ThemeData Material 3 (fontFamily 'Poppins')
│   └── widgets/
│       ├── app_drawer.dart       # ★ BARU — Drawer global (tab + Tentang + Keluar)
│       └── bakery_image.dart     # Pemetaan nama file gambar → asset, fallback
└── features/
    ├── catalog/screens/catalog_json_screen.dart  # ★ BARU — /catalog-json (FutureBuilder)
    ├── about/screens/about_screen.dart      # /about
    ├── auth/
    │   ├── screens/  splash_screen.dart, login_screen.dart, register_screen.dart
    │   ├── providers/auth_provider.dart
    │   └── repositories/user_repository.dart
    ├── home/screens/  main_screen.dart (Scaffold + Drawer + BottomNav), home_screen.dart
    ├── products/
    │   ├── screens/  menu_screen.dart, product_detail_screen.dart
    │   ├── providers/product_provider.dart
    │   ├── repositories/product_repository.dart
    │   └── widgets/product_card.dart
    ├── cart/
    │   ├── screens/cart_screen.dart
    │   └── providers/cart_provider.dart
    ├── orders/
    │   ├── screens/  checkout_screen.dart, order_status_screen.dart, order_detail_screen.dart
    │   └── providers/order_provider.dart
    ├── promo/providers/promo_provider.dart
    └── admin/
        ├── screens/  admin_main_screen.dart, admin_dashboard_tab.dart,
        │             admin_orders_tab.dart, admin_products_tab.dart, admin_promo_tab.dart
        └── widgets/  add_edit_product_dialog.dart, add_edit_promo_dialog.dart
```

**Aliran data satu arah:**

```
Widget (UI)  ──baca/tulis──►  Provider (ChangeNotifier)  ──►  Repository  ──►  DatabaseHelper (SQLite)
     ▲                                    │
     └──────── notifyListeners() ─────────┘
```

- **UI** tidak pernah menulis SQL; UI memanggil method provider.
- **Provider** menyimpan state + status loading/error, memanggil repository.
- **Repository** menyusun query SQL (JOIN produk + kategori + stok).
- **DatabaseHelper** singleton: satu koneksi `wib_bakery.db`, `PRAGMA foreign_keys = ON`.

---

## 8. Fitur Aplikasi

### 8.1 Alur customer

| # | Layar / Fitur | Detail perilaku |
|---|---|---|
| 1 | **Splash** (`/`) | Animasi logo 1.200 ms, jeda 2 detik, cek sesi → `/home` (customer), `/admin-home` (admin), atau `/login` |
| 2 | **Login** (`/login`) | Validasi email format + password, toggle lihat sandi, hash SHA-256, redirect sesuai `role`, tautan ke `/register` |
| 3 | **Register** (`/register`) | Form nama, email, telepon, password + konfirmasi; cek duplikat email/telepon; setelah sukses langsung ke `/home` |
| 4 | **Beranda** (tab 1) | Sapaan "Welcome, {nama}", pencarian, banner promo (carousel), chip kategori, "Terlaris Hari Ini" (urut `sold`), "Lihat Semua" → tab Menu, tombol hamburger |
| 5 | **Menu Bakery** (tab 2) | Pencarian produk, filter kategori, grid 2 kolom `ProductCard`, tombol hamburger |
| 6 | **Detail Produk** (`/product-detail`) | `SliverAppBar` 300 px + judul "Detail Produk", gambar, nama, rating, harga, deskripsi, stok, tombol **"Tambah ke Keranjang"** yang membuka *bottom sheet* (jumlah + catatan, tombol "Tambahkan ke Keranjang") |
| 7 | **Keranjang** (tab 3) | Daftar item + catatan, ubah jumlah (+/−), hapus item, alamat pengiriman, ringkasan (subtotal, ongkir, total), tombol "Pesan Sekarang" |
| 8 | **Checkout** (`/checkout`) | Alamat, daftar produk, input **kode promo**, pilih **metode pembayaran** (`cash` "Cash (Bayar di Tempat)" / `transfer` "Transfer Bank" / `ewallet` "E-Wallet"), catatan pesanan, ongkir tetap **Rp 10.000** (`static const double _shippingCost`), ringkasan total, tombol buat pesanan |
| 9 | **Status Pesanan** (tab 4) | Daftar pesanan milik pengguna dengan badge status berwarna; tap → detail |
| 10 | **Detail Pesanan** (`/order-detail`) | Info pesanan, daftar item, alamat, pembayaran, rincian biaya (subtotal/diskon/ongkir/total), **riwayat status** (timeline) |
| 11 | **Drawer** | Navigasi 4 tab + Tentang Aplikasi + Keluar (langsung logout, tanpa dialog) |
| 12 | **Tentang Aplikasi** (`/about`) | Deskripsi, fitur utama, info pengembang, tombol kembali/muat ulang |

### 8.2 Alur admin (`/admin-home`)

| Tab | Fitur |
|---|---|
| **Dashboard** | Statistik: **Total Omzet Selesai**, **Total Produk Menu**, **Perlu Diproses** (pending), **Stok Menipis (≤ 5)**; status "Sistem Bakery Aktif"; **"Aksi Cepat Admin"** (Kelola Pesanan, Manajemen Katalog & Stok, Kupon Promo); daftar pesanan terbaru; tombol keluar admin |
| **Pesanan** | Daftar seluruh pesanan + filter status, ubah status pesanan (`pending` → `processing` → `ready` → `completed`, plus `cancelled`), tap kartu → `/order-detail` |
| **Produk & Stok** | Daftar produk, tambah produk (nama, kategori, harga, stok, deskripsi), edit, hapus, ubah status aktif/nonaktif, update stok |
| **Promo** | Daftar promo, tambah/edit promo (kode, nama, tipe diskon `percent`/`fixed`, nilai, min. transaksi, maks. diskon), aktif/nonaktif, hapus dengan konfirmasi |

### 8.3 Aturan bisnis penting

| Aturan | Implementasi |
|---|---|
| Ongkos kirim | Flat **Rp 10.000** (`_shippingCost` di `CheckoutScreen`) |
| Total | `subtotal − diskon + ongkir` |
| Diskon persen | `subtotal × nilai%`, dibatasi `max_discount` |
| Diskon nominal | Nilai tetap (mis. Rp 10.000) |
| Syarat promo | Status aktif, dalam rentang tanggal, `subtotal ≥ min_transaction` |
| Stok | Berkurang saat pesanan dibuat; `sold` bertambah (dalam satu transaksi DB) |
| Status awal pesanan | `pending`, `payment_status = 'pending'` |
| Riwayat status | Setiap perubahan status dicatat di `order_status_history` |
| Hapus promo | Konfirmasi dialog sebelum menghapus |

---

## 9. Basis Data (SQLite)

- Nama file: **`wib_bakery.db`** (di direktori database aplikasi Android)
- Versi skema: **1** (`version: 1`, hanya `onCreate` — **belum ada `onUpgrade`**)
- `PRAGMA foreign_keys = ON` di `onConfigure`
- Semua tabel memakai `INTEGER PRIMARY KEY AUTOINCREMENT`

### 9.1 Daftar tabel (15)

| # | Tabel | Kolom utama | Relasi |
|---|---|---|---|
| 1 | `users` | `user_id`, `name`, `email` (unik), `phone` (unik), `password` (SHA-256), `role`, `photo`, `created_at`, `updated_at` | – |
| 2 | `user_address` | `address_id`, `user_id`, `label`, `receiver_name`, `phone`, `address_detail`, `city`, `postal_code`, `is_default` | → `users` (CASCADE) |
| 3 | `category` | `category_id`, `category_name` (unik), `description`, `image`, `status` | – |
| 4 | `product` | `product_id`, `category_id`, `product_name`, `description`, `price`, `image`, `status` (`active`/`inactive`), `sold`, `rating`, `created_at` | → `category` |
| 5 | `product_stock` | `stock_id`, `product_id` (unik), `quantity`, `min_stock` (default 5), `updated_at` | → `product` |
| 6 | `promo` | `promo_id`, `promo_code` (unik), `promo_name`, `discount_type`, `discount_value`, `min_transaction`, `max_discount`, `start_date`, `end_date`, `status` | – |
| 7 | `product_promo` | `product_promo_id`, `product_id`, `promo_id` | → `product`, `promo` |
| 8 | `cart` | `cart_id`, `user_id` (unik), `created_at` | → `users` (CASCADE) |
| 9 | `cart_detail` | `cart_detail_id`, `cart_id`, `product_id`, `quantity`, `note`, `price` | → `cart` (CASCADE), `product` |
| 10 | `orders` | `order_id`, `user_id`, `address_id`, `order_number` (unik), `subtotal`, `discount`, `shipping_cost`, `total_price`, `promo_code`, `status`, `order_date`, `note` | → `users`, `user_address` |
| 11 | `order_detail` | `order_detail_id`, `order_id`, `product_id`, `quantity`, `price`, `subtotal`, `note` | → `orders`, `product` |
| 12 | `payment` | `payment_id`, `order_id` (unik), `payment_method`, `payment_status`, `payment_date`, `transaction_id`, `amount` | → `orders` |
| 13 | `order_status_history` | `history_id`, `order_id`, `status`, `description`, `created_at` | → `orders` |
| 14 | `review` | `review_id`, `user_id`, `product_id`, `rating` (1–5), `comment`, `created_at` | → `users`, `product` |
| 15 | `favorite` | `favorite_id`, `user_id`, `product_id`, `created_at` (unik per user+produk) | → `users`, `product` |

### 9.2 Relasi inti (ERD ringkas)

```
users 1───N user_address          category 1───N product 1───1 product_stock
  │                                              │
  │ 1───1 cart ───N cart_detail ───N ────────────┘
  │
  │ 1───N orders ───N order_detail ───N product
  │          │ 1───1 payment
  │          │ 1───N order_status_history
  │
  └─ 1───N review, favorite, product_promo
promo 1───N product_promo
```

### 9.3 Seed data (otomatis saat database pertama kali dibuat)

| Data | Isi |
|---|---|
| Pengguna | 1 admin (`admin@wibbakery.com`) + 1 customer (`fanduy@gmail.com`) — lihat [Akun Demo](#12-akun-demo) |
| Alamat | 1 alamat customer: label "Rumah", Jl. Kebayoran Baru No. 12, Jakarta Selatan, 12120 |
| Kategori (4) | Roti, Kue, Pastry, Minuman |
| Produk (8) | Almond Croissant, Roti Sisir Mentega, Kue Lumpur Surga, Es Kopi Susu Aren, Cinnamon Roll, Sourdough Plain, Brownies Cokelat, Matcha Latte |
| Promo (2) | `WIBANGET` (diskon 20%, min. Rp 50.000, maks. Rp 30.000) dan `WIBNEW` (potongan Rp 10.000, min. Rp 30.000) |

> ⚠️ **Penting:** kedua promo seed memiliki `end_date = 2025-12-31`. Jika tanggal perangkat
> sudah melewati tanggal tersebut (mis. 2026), promo akan ditolak dengan pesan
> *"Kode promo sudah kadaluarsa"*. Solusi: buat promo baru dari **Admin → Promo**
> dengan tanggal yang valid. Detail di [Known Issues](#13-catatan-teknis--known-issues).

### 9.4 Reset / migrasi database

Karena `DatabaseHelper` baru memakai `onCreate` (belum `onUpgrade`), perubahan skema
**tidak otomatis** diterapkan pada instalasi lama. Untuk memulai dari nol:

```bash
# Hapus data aplikasi (menghapus wib_bakery.db)
adb shell pm clear com.wib.wib_bakery
# atau uninstall lalu install ulang
adb uninstall com.wib.wib_bakery
flutter run
```

Jika ingin menambah kolom/tabel di kemudian hari, naikkan `version` dan implementasikan
`onUpgrade` (mis. `ALTER TABLE ... ADD COLUMN ...`).

---

## 10. State Management & Model Data

### 10.1 Provider (5)

| Provider | Tanggung jawab | Method utama |
|---|---|---|
| `AuthProvider` | Sesi login, data pengguna aktif, peran | `login`, `register`, `logout`, `isAdmin`, `currentUser` |
| `ProductProvider` | Katalog, kategori, pencarian, CRUD admin | `loadAll`, `loadByCategory`, `search`, `addProduct`, `updateProduct`, `deleteProduct`, `updateStock` |
| `CartProvider` | Keranjang pengguna | `loadCart`, `addToCart`, `updateQuantity`, `removeItem`, `clearCart`, `subtotal`, `itemCount` |
| `OrderProvider` | Pembuatan & pelacakan pesanan | `createOrder` (transaksional), `loadUserOrders`, `loadAllOrders`, `updateStatus`, `loadStatusHistory` |
| `PromoProvider` | Validasi & CRUD promo | `applyPromo`, `removePromo`, `loadPromos`, `loadAllPromos`, `createPromo`, `updatePromo`, `togglePromoStatus`, `deletePromo` |

Kelima provider didaftarkan sebagai `ChangeNotifierProvider` biasa di `MultiProvider`
(`main.dart`) — **tidak** memakai `ProxyProvider`. Karena itu `CartProvider` dan
`OrderProvider` menerima `userId` sebagai parameter (`loadCart(userId)`,
`loadUserOrders(userId)`), dan layar yang memanggilnya mengambil
`context.read<AuthProvider>().currentUser!.userId`.

### 10.2 Model (8)

| Model | Field penting |
|---|---|
| `UserModel` | `userId`, `name`, `email`, `phone`, `password`, `role`, `photo`, `createdAt`, `updatedAt` (+ `isAdmin`) |
| `ProductModel` | `productId`, `categoryId`, `productName`, `description`, `price`, `image`, `status`, `sold`, `rating`, `stock`, `categoryName` |
| `CartModel` / `CartItemModel` | `cartId`, `userId`, item: `productId`, `productName`, `price`, `quantity`, `note`, `image`, `subtotal` |
| `OrderModel` | `orderId`, `userId`, `addressId`, `orderNumber`, `subtotal`, `discount`, `shippingCost`, `totalPrice`, `promoCode`, `status`, `orderDate`, `note`, items, payment |
| `PromoModel` | `promoId`, `promoCode`, `promoName`, `discountType`, `discountValue`, `minTransaction`, `maxDiscount`, `startDate`, `endDate`, `status` (+ `calculateDiscount`, `isValid`, `discountLabel`) |
| `AddressModel` | `addressId`, `userId`, `label`, `receiverName`, `phone`, `addressDetail`, `city`, `postalCode`, `isDefault` |
| `CategoryModel` | `categoryId`, `categoryName`, `description`, `image`, `status` |
| `ProductJsonModel` ★ | `id`, `name`, `description`, `price`, `image`, `category`, `rating`, `sold` — dari JSON asset (+ `formattedPrice`, `ratingStars`); `ProductListJson` membungkus `List<ProductJsonModel>` |

---

## 11. Spesifikasi Menjalankan Proyek

### 11.1 Kebutuhan perangkat lunak

| Komponen | Versi minimum | Versi terverifikasi |
|---|---|---|
| **Flutter SDK** | 3.24+ (stable) | **3.50.0** stable |
| **Dart SDK** | 3.0.0 (sesuai `environment: sdk: '>=3.0.0 <4.0.0'`) | **3.14.0** |
| **Android SDK** | API 24+ (mengikuti `flutter.minSdkVersion`) | **Android SDK 36.0.0** |
| **JDK** | 17+ (wajib untuk AGP 9.x) | **JBR 25.0.4** bawaan Android Studio (`C:\Program Files\Android\Android Studio\jbr`) |
| **Gradle / AGP / Kotlin** | – | Gradle **9.3.1**, AGP **9.1.1**, Kotlin dideklarasikan **2.4.0** di `settings.gradle.kts` (build melaporkan KGP **2.4.10**) |
| **Perangkat** | Emulator Android atau HP fisik (USB debugging) | Emulator **Pixel_10_Pro** tersedia |
| **RAM** | 8 GB (disarankan) | – |
| **OS pengembangan** | Windows 10/11, macOS, Linux | Windows 11 (25H2) |

> Folder `web/` sudah ada (hasil `flutter create --platforms=web .`), tetapi aplikasi
> **belum berjalan di browser**: `sqflite` tidak mendukung web tanpa adapter tambahan
> (mis. `sqflite_common_ffi_web`), dan `main()` menunggu `DatabaseHelper.instance.database`
> sebelum `runApp`. Untuk demo katalog saja, jalankan di emulator/HP Android.
> Platform desktop (`windows/`, `macos/`, `linux/`) belum di-*generate*.

### 11.2 Dependensi (`pubspec.yaml`)

| Paket | Versi | Fungsi |
|---|---|---|
| `provider` | `^6.1.2` | State management (ChangeNotifier) |
| `sqflite` | `^2.3.3+1` | Database SQLite lokal |
| `path` | `^1.9.0` | Menyusun path file database |
| `cached_network_image` | `^3.3.1` | Gambar jaringan + cache (cadangan untuk gambar non-asset) |
| `flutter_svg` | `^2.0.10+1` | Dukungan ikon/gambar SVG |
| `shimmer` | `^3.0.0` | Efek loading *skeleton* |
| `carousel_slider` | `^4.2.1` | Banner promo di Beranda |
| `shared_preferences` | `^2.2.3` | Preferensi/sesi ringan |
| `intl` | `^0.19.0` | Format tanggal & angka |
| `crypto` | `^3.0.3` | Hash password SHA-256 |
| `uuid` | `^4.4.2` | Nomor pesanan unik |
| `cupertino_icons` | `^1.0.8` | Ikon Cupertino |
| `flutter_iconly` | `^1.0.2` | Set ikon UI |
| `flutter_lints` (dev) | `^4.0.0` | Aturan lint |

### 11.3 Langkah instalasi & menjalankan

```bash
# 1. Masuk ke folder proyek
cd WIBakeryPendragonAncestorPertemuan4      # sesuaikan dengan lokasi clone Anda

# 2. Pastikan toolchain siap (harus tanpa error Android)
flutter doctor

# 3. Unduh dependensi
flutter pub get

# 4. Lihat perangkat/emulator yang tersedia
flutter devices
flutter emulators                 # contoh: Pixel_10_Pro
flutter emulators --launch Pixel_10_Pro

# 5. Jalankan aplikasi (debug)
flutter run

# Opsional: pilih perangkat tertentu
flutter run -d emulator-5554
```

### 11.4 Build APK

```bash
# Debug (paling cepat, untuk demo)
flutter build apk --debug
# → build/app/outputs/flutter-apk/app-debug.apk  (± 186 MB)

# Release (butuh signing; gunakan --split-per-abi agar kecil)
flutter build apk --release --split-per-abi
```

Install ke perangkat:

```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
```

### 11.5 Pemeriksaan kualitas

```bash
flutter analyze     # 0 error, 3 warning, 136 info (API deprecated Flutter 3.50)
flutter test        # 1 widget test lulus
dart format lib     # opsional: rapikan format
```

### 11.6 Aset

| Folder | Isi |
|---|---|
| `assets/images/` | 10 gambar JPG: `banner_promo.jpg`, `almond_croissant.jpg`, `roti_sisir.jpg`, `kue_lumpur.jpg`, `kopi_susu.jpg`, `cinnamon_roll.jpg`, `sourdough.jpg`, `brownies.jpg`, `matcha_latte.jpg`, `bread_default.jpg` (fallback) |
| `assets/icons/` | Kosong (sudah dideklarasikan di `pubspec.yaml`, siap diisi) |
| `assets/data/` | **`products.json`** — dataset katalog 8 item (id, name, description, price, image, category, rating, sold) |

`BakeryImage` memetakan kolom `image` di database (mis. `"roti"`, `"kue"`) ke file aset
yang sesuai, dan memakai `bread_default.jpg` bila gambar tidak ditemukan.

---

## 12. Akun Demo

Data ini dibuat otomatis oleh seed database saat aplikasi pertama kali dijalankan
(file `Data Akun Demo Untuk Login.txt` juga tersedia di root proyek).

**Admin**

```
Email    : admin@wibbakery.com
Password : admin123
```

**Customer**

```
Email    : fanduy@gmail.com
Password : customer123
```

Keduanya adalah **akun demo lokal** (bukan kredensial produksi); password disimpan
sebagai hash SHA-256 di tabel `users`.

---

## 13. Catatan Teknis & Known Issues

| # | Temuan | Dampak | Rekomendasi |
|---|---|---|---|
| 1 | **Promo seed kedaluwarsa** (`end_date = 2025-12-31`) | Kode `WIBANGET`/`WIBNEW` ditolak jika tanggal perangkat > 31 Des 2025 | Buat promo baru via Admin → Promo, atau ubah `end_date` di `database_helper.dart` lalu reset DB |
| 2 | **`addressId` di-hardcode `1`** di `CheckoutScreen` | Pesanan selalu memakai alamat `address_id = 1` (alamat seed) | Ambil alamat default dari `AddressModel`/provider alamat |
| 3 | **Font `Poppins` tidak dideklarasikan** di `pubspec.yaml` (tidak ada bagian `fonts:`) | Teks memakai font *fallback* sistem, bukan Poppins | Tambahkan file `assets/fonts/Poppins-*.ttf` + deklarasi `fonts:` |
| 4 | **`onUpgrade` belum diimplementasikan** (DB versi 1) | Perubahan skema tidak berlaku pada instalasi lama | Naikkan versi + tulis migrasi, atau `pm clear` saat pengembangan |
| 5 | **139 temuan `flutter analyze`** (3 warning + 136 info) | Tidak menggagalkan build; mayoritas `withOpacity` deprecated. 3 warning `unnecessary_null_comparison` ada di `admin_orders_tab.dart` (di luar fitur katalog) | Ganti `withOpacity(x)` → `withValues(alpha: x)`; rapikan pengecekan `null` di tab pesanan admin |
| 6 | **Setelah checkout** diarahkan ke `/home`, bukan detail/status pesanan | Pengguna harus membuka tab Status Pesanan untuk melihat pesanan baru | Pertimbangkan `pushNamed(orderDetail, arguments: newOrderId)` |
| 7 | **Platform hanya Android** | Tidak bisa `flutter run -d chrome/windows` | Jalankan `flutter create --platforms=web .` bila perlu (sqflite butuh adapter) |
| 8 | **Folder `android/build/` belum di-*ignore*** | Artefak build muncul sebagai untracked | Tambahkan `android/build/` ke `.gitignore` |
| 9 | **`assets/icons/` kosong** | Tidak ada ikon kustom | Isi atau hapus deklarasi folder |
| 10 | **Tabel `review` & `favorite` belum dipakai UI** | Fitur rating/favorit belum aktif | Kembangkan pada pertemuan berikutnya |
| 11 | **Test hanya smoke test** | Cakupan pengujian rendah | Tambah widget test untuk login, keranjang, dan navigasi route |
| 12 | **Peringatan versi toolchain saat build** | Build sukses, tetapi Flutter memperingatkan dukungan AGP 9.1.1 dan KGP 2.4.10 "akan segera dihentikan" dan menyarankan Kotlin ≥ 2.4.20 | Naikkan `org.jetbrains.kotlin.android` di `settings.gradle.kts` ke ≥ 2.4.20 saat ingin upgrade; untuk sekarang aman diabaikan (atau pakai `--android-skip-build-dependency-validation`) |
| 13 | **Status `delivery` tidak bisa dipilih admin** | `OrderModel`/`OrderStatusScreen`/`AppColors` mengenali `delivery` ("Dalam Pengiriman"), tetapi daftar pilihan di `admin_orders_tab.dart` hanya 5 status (tanpa `delivery`) | Tambahkan `{'key': 'delivery', 'label': 'Dikirim'}` ke daftar status admin |
| 14 | **Jeda buatan 1 detik** di `_loadProductsFromAsset()` | Kondisi *loading* jadi terlihat lebih lama dari yang seharusnya | Hapus `Future.delayed` sebelum dipakai nyata (lihat [3.8](#38-catatan-jujur-tentang-implementasi-ini)) |
| 15 | **Remote API (`http`) belum ada** | Hanya asset JSON lokal yang didukung; aplikasi tidak bisa memperbarui katalog tanpa rilis baru | Tambahkan lapisan `http.get` + pemeriksaan status 200/400/500 di atas model yang sudah ada |
| 16 | **Sumber data ganda** — katalog JSON vs produk SQLite | Daftar produk di halaman katalog bisa berbeda dengan Menu Bakery | Satukan sumber data (JSON → seed SQLite) atau jadikan JSON sebagai sumber tunggal |

---

## 14. Troubleshooting

| Gejala | Penyebab | Solusi |
|---|---|---|
| `flutter: command not found` | Flutter tidak ada di `PATH` | Tambahkan `C:\...\flutter\bin` ke Environment Variables, buka terminal baru |
| `Unable to locate Android SDK` | `ANDROID_HOME` belum diset | Set `ANDROID_HOME=%LOCALAPPDATA%\Android\sdk` dan `PATH` ke `platform-tools` |
| `Android license status unknown` | Lisensi SDK belum diterima | `flutter doctor --android-licenses` lalu tekan `y` |
| `cmdline-tools component is missing` | Komponen SDK hilang | Install "Android SDK Command-line Tools" via SDK Manager |
| `java: command not found` (di Git Bash) | `java` tidak ada di `PATH`; Gradle memakai JBR bawaan Android Studio | Tidak perlu diperbaiki — build tetap jalan. Bila perlu, set `JAVA_HOME` ke folder `jbr` Android Studio |
| Gradle gagal / lambat | Cache korup atau unduhan pertama | `flutter clean && flutter pub get`, lalu jalankan ulang (unduhan Gradle 9.3.1 butuh waktu) |
| `Execution failed for task ':app:...'` | Konflik versi plugin | Cek `android/settings.gradle.kts` (AGP 9.1.1, Kotlin 2.4.0), `flutter pub upgrade` |
| Emulator tidak terdeteksi | Emulator belum booting | `flutter emulators --launch Pixel_10_Pro`, tunggu hingga home screen, lalu `flutter devices` |
| Database lama membuat data aneh | Skema lama tersimpan | `adb shell pm clear com.wib.wib_bakery` |
| Kode promo ditolak | Promo seed kedaluwarsa | Lihat Known Issue #1 |
| Layar error "Halaman tidak ditemukan" | Route tidak terdaftar di `AppRouter.routes` | Daftarkan route + konstanta baru |

---

## 15. Checklist Rubrik & Skenario Uji

### 15.1 Pemenuhan tugas Pertemuan 8

| Ketentuan tugas | Status | Bukti |
|---|---|---|
| Minimal tiga halaman utama + nama route | ✅ | 18 halaman, **10 named route** (`/`, `/login`, `/register`, `/home`, `/admin-home`, `/product-detail`, `/checkout`, `/order-detail`, `/about`, `/catalog-json`) |
| Named route untuk seluruh perpindahan | ✅ | Semua `Navigator.*` memakai `AppRouter.*`; tidak ada `MaterialPageRoute` lepas di layar |
| Kirim data produk ke halaman detail via `arguments` | ✅ | `pushNamed(productDetail, arguments: product)` + validasi tipe di `ProductDetailScreen` |
| Bottom navigation sebagai menu utama | ✅ | 4 item + badge keranjang, `IndexedStack` menjaga state |
| Drawer atau tab | ✅ | **Drawer** global (`AppDrawer`) + menu Tentang Aplikasi |
| Dokumentasi peta route & tampilan | ✅ | Bagian [5](#5-peta-route-lengkap), [6](#6-diagram-alur-navigasi), [8](#8-fitur-aplikasi) di README ini |

### 15.2 Pemenuhan tugas Pertemuan 9

| Ketentuan tugas | Status | Bukti |
|---|---|---|
| File JSON minimal **8 item** katalog | ✅ | `assets/data/products.json` — tepat 8 item, 8 atribut seragam |
| Didaftarkan pada `pubspec.yaml` | ✅ | Bagian `flutter: assets:` ([3.2](#32-format-dataset-json)) |
| Model data Dart + `fromJson` & `toJson` | ✅ | `lib/core/models/product_json_model.dart` ([3.3](#33-model-data-dart-fromjson--tojson)) |
| Muat data asinkron + tampilkan dengan `FutureBuilder` | ✅ | `catalog_json_screen.dart` ([3.4](#34-pemuatan-asinkron-dengan-rootbundle), [3.5](#35-futurebuilder-dan-empat-kondisi)) |
| Tangani kondisi kosong & kesalahan pemuatan | ✅ | 4 kondisi (`waiting` / `hasError` / kosong / berhasil) + screenshot |
| Dokumentasi struktur data & hasil pengujian | ✅ | Bagian 3 + `docs/screenshots/` |

### 15.3 Skenario uji manual

| # | Skenario | Langkah | Hasil yang diharapkan |
|---|---|---|---|
| 1 | Splash → Login | Buka aplikasi tanpa sesi | Splash 2 detik → `/login` |
| 2 | Login customer | `fanduy@gmail.com` / `customer123` | Masuk `/home`, sapaan "Welcome, Fanduy" |
| 3 | Login admin | `admin@wibbakery.com` / `admin123` | Masuk `/admin-home` dengan 4 tab |
| 4 | Buka drawer | Tap ikon hamburger di Beranda/Menu/Keranjang/Status | Drawer terbuka, item aktif tersorot |
| 5 | Pindah tab via drawer | Tap "Keranjang" di drawer | Drawer tertutup, tab Keranjang aktif |
| 6 | Tentang Aplikasi | Drawer → Tentang Aplikasi | `/about` tampil; tombol back kembali ke tab asal |
| 7 | Detail produk | Tap kartu produk di Beranda | `/product-detail` menampilkan **produk yang benar** (bukan produk pertama) |
| 8 | Argumen salah | Panggil `/product-detail` tanpa argumen (uji kode) | Layar error argumen, bukan crash |
| 9 | Tambah ke keranjang | Detail produk → jumlah + catatan → "Tambahkan ke Keranjang" | Badge keranjang bertambah, SnackBar sukses |
| 10 | Checkout | Keranjang → "Pesan Sekarang" → pilih pembayaran → buat pesanan | Pesanan tersimpan, status `pending`, kembali ke `/home`, SnackBar "Pesanan berhasil dibuat" |
| 11 | Detail pesanan | Tab Status → tap kartu pesanan | `/order-detail` dengan `orderId` yang benar + timeline status |
| 12 | Route tidak dikenal | `pushNamed('/tidak-ada')` | Layar "Halaman tidak ditemukan" + tombol "Kembali ke Beranda" |
| 13 | Admin ubah status | Admin → Pesanan → ubah status | Status berubah, riwayat status bertambah, dashboard ikut ter-update |
| 14 | Admin tambah produk | Admin → Produk & Stok → Tambah | Produk muncul di katalog customer |
| 15 | Logout | Drawer → Keluar (langsung, tanpa dialog) | Kembali ke `/login`; `pushReplacementNamed` membuat tombol *back* tidak kembali ke halaman sebelumnya |
| 16 | Katalog JSON | Drawer → "Katalog JSON (Tugas P9)" | `/catalog-json` tampil, indikator *loading* singkat, lalu **"Total 8 produk ditemukan"** |
| 17 | Katalog — data kosong | Ganti isi `products.json` jadi `{"data": []}`, build ulang | Pesan **"Data Produk Kosong"**, bukan layar putih atau *crash* |
| 18 | Katalog — gagal muat | Ubah path asset ke berkas yang tidak ada, build ulang | Pesan **"Gagal Memuat Data"** + tombol **Coba Lagi** |
| 19 | Katalog — detail produk | Tap salah satu kartu produk | *Bottom sheet* berisi nama, deskripsi, harga, rating, jumlah terjual |

---

## 16. Rencana Pengembangan

1. **Manajemen alamat** — form tambah/ubah alamat, pilih alamat saat checkout (menghapus `addressId = 1`).
2. **Pembayaran** — unggah bukti transfer, verifikasi pembayaran oleh admin (`payment_status`).
3. **Rating & favorit** — aktifkan tabel `review` dan `favorite` yang sudah ada.
4. **Migrasi database** — implementasi `onUpgrade` + versi skema.
5. **Tema & font** — bundel font Poppins, dukungan *dark mode* (`AppColors.backgroundDark` sudah tersedia).
6. **Pengujian** — widget test untuk login, keranjang, checkout, dan seluruh route.
7. ~~**Screenshot dokumentasi** — tambahkan `docs/screenshots/`~~ ✅ sudah ditambahkan pada Pertemuan 9.
8. **Remote API** — ambil katalog dari server (`http`) dengan pemeriksaan status 200/400/500, memakai model `ProductJsonModel` yang sudah ada.
9. **Satukan sumber data** — jadikan JSON/SQLite satu sumber tunggal agar halaman katalog dan Menu Bakery selalu konsisten.
10. **Hapus jeda buatan** di `_loadProductsFromAsset()` dan tambahkan *pull-to-refresh* untuk memuat ulang data.

---

## 17. Pertemuan 11 — Integrasi Firebase & Cloud Firestore

Backend aplikasi ditambahkan sebagai layanan siap pakai (Backend-as-a-Service).
Pengembangan memakai **Firebase Emulator Suite** agar praktikum berjalan lokal
tanpa kuota berbayar dan data uji tidak tercampur data produksi.

### 17.1 Paket & konfigurasi

| Hal | Isi |
|---|---|
| Dependensi | `firebase_core` (inisialisasi), `cloud_firestore` (basis data dokumen), `firebase_auth` (autentikasi) |
| Inisialisasi | `WidgetsFlutterBinding.ensureInitialized()` → `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` → `useFirestoreEmulator`/`useAuthEmulator` dalam `kDebugMode` + `try-catch` → `runApp()` (`lib/main.dart`) |
| `firebase_options.dart` | Placeholder project `demo-wibakery` untuk jalur emulator lokal. **Upgrade:** `firebase login` lalu `flutterfire configure --project=NAMA_PROJECT` menghasilkan file resmi dari CLI |
| Prasyarat | Node.js (Firebase CLI) + Java SDK versi 17+ (Emulator Suite). Di mesin ini Java diambil dari `C:\Program Files\Android\Android Studio\jbr` |

> Catatan paket layanan modul: **Spark** gratis ($0/bulan, tanpa Billing,
> kuota harian terbatas — cukup untuk belajar) vs **Blaze** pay-as-you-go
> (wajib Google Cloud Billing, untuk produksi). Proyek ini sengaja tetap
> di jalur emulator-project demo sehingga tidak ada biaya apa pun.

### 17.2 Firebase Emulator Suite

```powershell
cd WIBakeryPendragonAncestor
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
firebase emulators:start --only firestore,auth,hosting,ui
```

| Layanan | Port | Alamat |
|---|---|---|
| Emulator UI | 4000 | http://localhost:4000 |
| Cloud Firestore | 8080 | — |
| Firebase Authentication | 9099 | — |
| Firebase Hosting | 5000 | http://localhost:5000 |

Konfigurasi tersimpan di `firebase.json` + `.firebaserc` (project `demo-wibakery`).
Seed akun demo dan katalog (aman dijalankan ulang):

```powershell
python scripts/seed_firebase_emulator.py
```

### 17.3 Struktur data Cloud Firestore

Hirarki `collection → document (field JSON) → subcollection`. Berbeda
dengan SQL: tidak ada tabel-baris, skema tetap, dan join — Firestore
bersifat schemaless sehingga validasi dilakukan di aplikasi dan rules.

| Collection | Field | Keterangan |
|---|---|---|
| `products` | `product_id, category_id, category_name, product_name, description, price, image, status, sold, rating, created_at, stock` | Katalog. Dibaca publik; tulis hanya admin |
| `categories` | `category_id, category_name, description, image, status` | Kategori katalog |
| `users/{uid}` | `name, email, phone, role, photo, created_at, updated_at` | Profil + peran (`admin`/`customer`). ID dokumen = `uid` Firebase Auth. Password **tidak** disimpan di Firestore |
| `orders/{orderId}` | `userId (= uid), total, ...` | Disiapkan untuk kepemilikan berbasis uid |
| `orders/{orderId}/items/{itemId}` | `productId, qty, price` | Subcollection item pesanan |

Lokasi database dipilih sekali saat pembuatan project dan tidak dapat
diubah, karena itu rancangan collection dibuat sejak awal. Mode `test`
memberikan akses terbuka 30 hari hanya untuk pengembangan — aplikasi
yang sudah dirilis wajib memakai mode `production` + security rules.

### 17.4 Penulisan data dari Flutter

Form admin (`AddEditProductDialog` → `ProductProvider` → `ProductRepository`)
menulis secara asinkron dengan `await` setelah input `trim()` dan validasi:

- Tambah: `collection('products').doc()` menghasilkan ID otomatis →
  `await docProduk.set(produkJson)` (ID cermin `product_id` integer ikut
  disimpan agar cart/checkout SQLite lama tetap kompatibel)
- Varian tersedia di repository: `set(..., SetOptions(merge: true))`
  untuk gabung tanpa hapus field lama, `update()` untuk ubah sebagian,
  `delete()` untuk hapus permanen

Bukti P11: dokumen yang ditambah dari form admin terlihat langsung di
**Emulator UI port 4000 → Firestore → products**.

| ![Firestore products](docs/screenshots/06_emulator_firestore_products.png) | ![Auth users](docs/screenshots/07_emulator_auth_users.png) |
|---|---|
| Emulator UI → Firestore → `products/{id}` (8 dokumen, field `product_name`, `price`, `status`, `stock` lengkap). | Emulator UI → Authentication (akun `admin@wibbakery.com` + `fanduy@gmail.com`, provider email). |

| ![Users admin](docs/screenshots/08_emulator_firestore_users_admin.png) | ![Hosting admin](docs/screenshots/09_hosting_login_admin.png) |
|---|---|
| Emulator UI → Firestore → `users/{uid}` profil admin, `role: "admin"`. | Aplikasi web hosting emulator `:5000` — login admin berhasil, masuk panel admin. |

---

## 18. Pertemuan 12 — Autentikasi Firebase, Security Rules & Hosting

### 18.1 Pembacaan data: `get()` vs `snapshots()`

| Cara | Hasil | Widget | Kapan dipakai |
|---|---|---|---|
| `get()` | `Future` satu snapshot, perlu dipanggil ulang | `FutureBuilder` | Data jarang berubah, hemat kuota, baca sekali jalan |
| `snapshots()` | `Stream` pembaruan otomatis | `StreamBuilder` | Katalog, stok, pesanan yang harus selalu mutakhir |

Katalog memakai kueri **`where('status', isEqualTo: 'active').orderBy('sold', descending: true).limit(100)`**
di atas `snapshots()`. Stream dibuat **sekali** di provider (bukan di
`build()`) agar tidak berlangganan berulang. Tiap dokumen diubah lewat
`ProductModel.fromFirestore` dengan nilai cadangan untuk field kosong
agar aplikasi tidak berhenti. Pencarian dan filter kategori dilakukan
di memori atas hasil stream. Layar bukti: route **`/catalog-firestore`**
dengan kondisi loading, error, kosong, dan data lengkap.
Kueri gabungan multi-field umumnya memerlukan *composite index* di
konsol Firebase — versi ini sengaja memakai satu kueri sederhana.

### 18.2 Firebase Authentication

- Register: `createUserWithEmailAndPassword` → buat profil `users/{uid}` role `customer`
- Login: `signInWithEmailAndPassword`; Logout: `signOut`
- Navigasi otomatis: `authStateChanges()` dipantau provider; splash
  menunggu status siap lalu memilih `AdminMainScreen` atau halaman pelanggan
- Error `FirebaseAuthException` diterjemahkan dari `e.code`
  (`invalid-email`, `user-not-found`, `wrong-password`/`invalid-credential`,
  `weak-password`, `email-already-in-use`, `network-request-failed`)
  menjadi pesan ramah di `SnackBar`
- Pengujian memakai Auth Emulator port **9099**

Akun demo emulator (setelah seed):

| Role | Email | Password |
|---|---|---|
| Admin Bakery | `admin@wibbakery.com` | `admin123` |
| Customer Demo | `fanduy@gmail.com` | `customer123` |

Akun ini hanya ada di emulator lokal, bukan akun cloud sungguhan.

### 18.3 Security Rules (proteksi di server)

Pembatasan menu di UI saja tidak cukup — route `/admin-home` kini juga
digate berdasarkan role, dan perlindungan sebenarnya ada di
`firestore.rules`:

- `products` & `categories`: `allow read: if true;` — tulis hanya `isAdmin()`
  (role dibaca dari dokumen `users/{uid}` server-side)
- `users/{uid}`: hanya pemilik; `create` wajib `role == 'customer'` dan
  `update` tidak boleh mengubah role — jalur eskalasi ke admin tertutup
- `orders`: pemilik (`request.resource.data.userId` saat create) atau admin

Hasil uji nyata di emulator: publik/customer-auth membaca katalog,
customer & anon menulis produk **ditolak 403**, admin menulis berhasil,
customer menaikkan role sendiri **ditolak 403**. Promosi ke admin
dilakukan manual lewat Emulator UI (ubah field `role` menjadi `admin`).

### 18.4 Deployment web

```powershell
flutter build web --release --dart-define=USE_EMULATOR=true
firebase emulators:start --only hosting   # http://localhost:5000
# Publikasi sungguhan (setelah login + project cloud):
# firebase deploy --only hosting
```

> Flag `USE_EMULATOR=true` wajib untuk demo lokal/web HP: tanpa flag
> itu build release tidak mengarahkan SDK ke emulator (§19 Langkah 3).

`firebase.json` mengarahkan direktori publik ke `build/web` dengan
rewrite SPA ke `/index.html`. Distribusi lain dari basis kode yang sama:
`flutter build apk --debug` (uji Android), `flutter build appbundle`
(Google Play), `flutter build ipa` (iOS, memerlukan macOS).

Bukti hosting lokal (`:5000`, login admin nyata ke Firestore emulator):

| ![Hosting admin products](docs/screenshots/10_hosting_admin_products_firestore.png) |
|---|
| Panel admin → Produk & Stok: 8 produk Firestore tampil real-time (nama, harga, stok, terjual) dari collection `products`. |

### 18.5 Pemenuhan rubrik P11 & P12

**P11:** konfigurasi emulator + flutterfire placeholder (20%),
minimal dua collection terdefinisi (20%), form tervalidasi (25%),
dokumen tersimpan di Firestore (20%), dokumentasi + screenshot (15%).

**P12:** stream + kondisi loading/kosong/gagal (25%),
daftar/masuk/keluar + pesan error (25%), menu admin hanya role admin (20%),
rules teruji emulator (15%), build web + hosting lokal (15%).

### 18.6 Catatan jujur implementasi

1. **Hibrida disengaja.** Cart/checkout/orders lama tetap memakai SQLite
   lokal (`product_id`/`user_id` integer). Firestore adalah sumber
   katalog, autentikasi, profil, dan role. Migrasi total cart/order ke
   Firestore adalah pekerjaan lanjutan, bukan syarat rubrik P11–P12.
2. **`firebase_options.dart` masih placeholder demo.** Untuk project
   cloud asli: `firebase login` → buat project → aktifkan Email/Password
   di Authentication → `flutterfire configure` → `firebase init`
   (Firestore + Hosting) → ganti `useFirestoreEmulator` hanya saat debug.
3. Seed katalog web memakai `assets/data/products.json` karena SQLite
   tidak tersedia di web; seed Android memakai data SQLite yang ada.
4. **Cart di web = memori per sesi.** SQLite selalu melempar
   `StateError` di web (`database_helper.dart`), jadi di web
   `CartProvider` memakai jalur memori (`useMemory ?? kIsWeb`):
   tambah/kurangi/hapus item bekerja penuh selama sesi, tetapi isi
   keranjang hilang saat refresh, logout, atau pindah akun. Di
   Android cart tetap persisten di SQLite seperti semula. Upgrade
   path: cart per-user di Firestore (`carts/{uid}/items`) bila isi
   keranjang harus bertahan lintas sesi.

---

## 19. Mulai dari Nol — Cara Menjalankan Proyek (LAN / Presentasi)

> Panduan ini untuk membuka proyek dari keadaan mati total sampai
> aplikasi tampil di HP. Semua langkah sudah terbukti di mesin ini.
> Jalur resmi modul P11–P12: **Firebase Emulator Suite lokal**
> (tanpa login Google, tanpa billing, data uji tidak tercampur
> produksi). Project cloud asli tidak dipakai di jalur ini.

### 19.1 Prasyarat (sekali pasang)

| Perangkat lunak | Fungsi |
|---|---|
| Flutter SDK (stable) 3.24+ — terverifikasi 3.50.0, Dart 3.14 | Build aplikasi (`flutter build web/apk`, `flutter analyze`, `flutter test`) |
| Node.js LTS 20+ — terverifikasi 26.x | Menjalankan Firebase CLI (`firebase-tools`) + seed `scripts/seed_firebase_emulator.mjs` |
| firebase-tools 13+ — terverifikasi 15.38.1 (`npm install -g firebase-tools`) | `firebase emulators:start` |
| Java JDK 17+ | Menjalankan Firebase Emulator Suite (Firestore). Boleh JBR bawaan Android Studio (`C:\Program Files\Android\Android Studio\jbr`) atau JDK sistem; set `JAVA_HOME` bila `java` tidak di PATH |
| Android SDK + emulator | Hanya jalur emulator Android. AVD apa pun bisa (contoh di mesin ini `wib_pixel`); buat via Android Studio → Device Manager bila belum ada |
| Python 3 (opsional) | Hanya untuk seed alternatif `scripts/seed_firebase_emulator.py`; seed Node (`.mjs`) tidak butuh Python |

### 19.2 Urutan menjalankan (setiap kali presentasi)

Buka terminal (Git Bash / PowerShell) di folder proyek:

```
C:\Users\Velgrynd\Documents\Projek\WIBakeryPendragonAncestor
```

**Cara cepat (sekali klik):** double-click `MULAI_DEMO.bat` di folder
proyek. Script `scripts/mulai-demo.ps1` menyalakan emulator di jendela
baru, menunggu siap, menjalankan seed, lalu mencetak URL HP (IP LAN
ditemukan otomatis). Langkah 1–4 di bawah adalah versi manualnya.

**Langkah 1 — Nyalakan emulator Firebase** (jendela terminal ini dibiarkan terbuka):

Di folder proyek ini (sesuaikan path-nya di mesin kamu):

```bash
export JAVA_HOME="/c/Program Files/Android/Android Studio/jbr"   # hanya bila java tidak ada di PATH
export PATH="$JAVA_HOME/bin:$PATH"
firebase emulators:start --only firestore,auth,hosting,ui
```

Di mesin tanpa Android Studio, JDK sistem cukup: pastikan `java -version`
menjawab 17+ lalu lewati dua baris `JAVA_HOME` di atas.

Tunggu tulisan `All emulators ready!`. Port: UI **4000**, Hosting **5000**,
Firestore **8080**, Auth **9099**. Semua sudah bind `0.0.0.0`
(terlihat dari HP di Wi-Fi yang sama) lewat `firebase.json`.

**Langkah 2 — Isi data demo** (terminal kedua; aman dijalankan ulang):

```bash
node scripts/seed_firebase_emulator.mjs
```

(Versi Python setara: `python scripts/seed_firebase_emulator.py`.)

Hasil yang diharapkan:

```
admin uid ... | customer uid ...
seeded 8 produk
seeded 4 kategori: Pastry, Kue, Roti, Minuman
```

Script ini membuat akun admin/customer, profil `users/{uid}`
dengan `role`, 8 produk ke `products`, dan 4 kategori ke
`categories`. **Data emulator hidup di memori** — setiap emulator
di-restart, data hilang, jadi langkah ini wajib diulang.

**Langkah 3 — Build web untuk demo HP** (terminal kedua):

```bash
flutter build web --release --dart-define=USE_EMULATOR=true
```

Flag `USE_EMULATOR=true` wajib. Tanpa flag itu `kDebugMode` selalu
`false` di web release, kode `useFirestoreEmulator/useAuthEmulator`
dibuang compiler, dan HP menembak project cloud placeholder
`demo-wibakery` → login gagal dengan banner error merah.

**Langkah 4 — Buka di HP** (Wi-Fi HP = Wi-Fi laptop):

1. Di laptop jalankan `ipconfig`, catat **IPv4 Address** adapter yang aktif
   (bisa berubah kalau
   Wi-Fi disconnect/reconnect).
2. Di browser HP buka: `http://<IPv4-laptop>:5000`
   (contoh: `http://192.168.55.10:5000`).
3. Login: `fanduy@gmail.com` / `customer123` (customer) atau
   `admin@wibbakery.com` / `admin123` (admin).
4. Bukti data: Emulator UI `http://<IPv4-laptop>:4000` → Firestore →
   collection `products` / `categories` / `users`.

**Langkah 5 (opsional) — Emulator Android native:**

```bash
flutter emulators --launch <avd-kamu>        # contoh mesin ini: wib_pixel
flutter run                                  # debug otomatis ke 10.0.2.2 (lib/main.dart)
```

Alternatif manual (emulator.exe + adb langsung) juga bisa; intinya app
debug selalu diarahkan ke host `10.0.2.2` = laptop kamu dari dalam emulator.

Di Android Emulator host Firebase adalah `10.0.2.2`; cleartext HTTP
ke host itu diizinkan khusus lewat
`android/app/src/main/res/xml/network_security_config.xml`
(domain produksi tetap HTTPS).

### 19.3 Troubleshooting cepat

| Gejala | Penyebab & fix |
|---|---|
| HP tidak bisa buka link | Beda Wi-Fi, atau IP berubah. Samakan Wi-Fi, cek `ipconfig` lagi |
| Login error merah di web HP | Build web tanpa `--dart-define=USE_EMULATOR=true`, atau cache browser lama. Rebuild + tambahkan `?v=2` di akhir URL |
| Login `network-request-failed` | Emulator Firebase mati. Nyalakan lagi (Langkah 1) lalu seed ulang (Langkah 2) |
| Katalog/produk kosong | Seed belum jalan atau emulator baru restart. Jalankan Langkah 2 |
| Port sudah dipakai | Proses emulator lama masih hidup. Ambil PID dari `netstat -ano \| grep LISTENING \| grep ":8080 "` lalu `taskkill /F /PID <pid>` (di Git Bash pakai single-slash `/F /PID`) |
| `Cleartext HTTP traffic ... not permitted` di Android | `network_security_config.xml` belum terpasang di APK. Rebuild APK |
| Halaman web putih | SQLite dibuka di web. Helper sudah dilempar-guard `kIsWeb`; pastikan build terbaru (`lib/main.dart` skip init DB di web) |
| Keranjang selalu kosong / tombol +− tidak bereaksi (web) | Build lama sebelum fix cart memori (§18.6 poin 4). Rebuild: `flutter build web --release --dart-define=USE_EMULATOR=true`, lalu buka dengan cache-buster `?v=cartfix` |
| `firebase` / `flutter` / `java` tidak dikenali di laptop teman | PATH belum diset. Cek: `flutter doctor`, `node -v`, `npm i -g firebase-tools`, `java -version` (17+) |
| `java` tidak ada, Android Studio ada | Pakai JBR: set `JAVA_HOME` ke `C:\Program Files\Android\Android Studio\jbr` (persis Langkah 1) |
| Build web baru tapi login tetap gagal | Cache browser HP lama. Rebuild dengan flag, buka URL + `?v=segar`, atau hard-refresh |

### 19.4 Batas jujur jalur ini

- Ini **bukan** project cloud sungguhan: `firebase_options.dart` masih
  placeholder `demo-wibakery`, `google-services.json` belum ada,
  `flutterfire configure` belum dijalankan (perlu `firebase login`).
  Sesuai modul P11–P12 jalur emulator lokal memang yang diminta.
- Cart/checkout/order lama tetap SQLite (hibrida). Firestore adalah
  sumber katalog, autentikasi, profil, dan role.
- Beda jaringan (HP di luar Wi-Fi laptop) tidak bisa mengakses
  emulator. Untuk itu perlu deploy cloud
  (`firebase deploy --only hosting` + project asli) — di luar
  syarat rubrik P11–P12.
- Jawaban kuis modul ada di `JAWABAN_KUIS_P11_P12.md`.

---

<div align="center">

**WIB Bakery** · Pemrograman Mobile · Pertemuan 9–12 — JSON, Provider, SQLite, Firebase, Auth & Hosting  
Dibangun dengan Flutter, Provider, SQLite, dan Cloud Firestore (Emulator Suite)

</div>
