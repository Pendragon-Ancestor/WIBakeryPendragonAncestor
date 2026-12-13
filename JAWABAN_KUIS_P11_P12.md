# Bank Jawaban Kuis J — Modul P11 & P12 (buat presentasi besok)

Pertemuan 11
1. Spark vs Blaze — Spark gratis $0/bulan tanpa Billing, kuota harian. Blaze pay-as-you-go, wajib Google Cloud Billing, untuk produksi.
2. flutterfire configure — menghubungkan proyek Flutter lokal ke project Firebase cloud; menghasilkan `lib/firebase_options.dart` (dan konfigurasi platform).
3. Firebase.initializeApp() sebelum runApp() — inisiasi layanan wajib selesai dulu agar pemanggilan Auth/Firestore berikutnya valid; FirebaseOptions dari DefaultFirebaseOptions.currentPlatform.
4. Keuntungan Emulator Suite — simulasi lokal: tanpa kuota berbayar, data uji tidak tercampur produksi, jalan tanpa internet stabil.
5. Prasyarat — Node.js (Firebase CLI) + Java SDK 17+ (Emulator Suite). Di mesin ini Java dari Android Studio JBR.
6. Collection vs document — collection = wadah kelompok dokumen; document = satu catatan berisi field JSON (id unik).
7. Subcollection — collection di dalam document; dipakai untuk data berelasi satu-ke-banyak (mis. orders/{id}/items).
8. Lokasi database dipilih cermat — lokasi Firestore hanya bisa dipilih sekali saat project dibuat dan menentukan latensi; tidak bisa diubah belakangan.
9. set vs update vs merge — set(menulis penuh, menimpa), update(ubah field tertentu), set(merge:true)(gabung tanpa hapus field lama).

Pertemuan 12
1. get vs snapshots — get = Future sekali jalan, tampil FutureBuilder, hemat kuota; snapshots = Stream real-time, tampil StreamBuilder, update otomatis.
2. StreamBuilder lebih tepat kapan — data harus selalu mutakhir (katalog, stok, pesanan). FutureBuilder untuk data jarang berubah.
3. where + composite index — where memfilter field; gabungan multi-field (mis. status + orderBy sold) butuh composite index di konsol agar kueri tidak error. Versi ini sengaja satu kueri sederhana.
4. Stream jangan dibuat di build() — build dipanggil berulang; membuat stream di situ berlangganan berkali-kali dan boros. Buat sekali di provider/state.
5. Cegah crash field kosong — fromFirestore/fromJson beri nilai cadangan (default) untuk field kosong; aplikasi tidak berhenti.
6. authStateChanges — stream status login; UI mengikuti: belum login → login page, sudah login → home sesuai role.
7. Aktifkan provider dulu — metode Email/Password harus diaktifkan di konsol Firebase Authentication sebelum signIn bisa dipakai.
8. Transaction vs batch — transaction: baca+tulis atomik dengan retry otomatis (konsistensi ketat); batch: banyak tulis sekaligus, sekali commit, tanpa baca.
9. Hosting emulator vs deploy — emulators:start --only hosting = uji lokal port 5000; firebase deploy --only hosting = publikasi ke internet. Modul cukup yang lokal.
10. apk vs appbundle vs ipa — apk debug buat uji Android, appbundle buat Google Play, ipa khusus iOS (perlu macOS).

Checklist presentasi besok
1. Nyala emulator + seed: python scripts/seed_firebase_emulator.py
2. Buka http://<IP-LAN-laptop>:5000 di HP (Wi-Fi sama), Emulator UI http://<IP-LAN>:4000
3. Akun: admin@wibbakery.com/admin123 | fanduy@gmail.com/customer123
4. Jujur soal hibrida: cart/checkout SQLite, katalog+auth+role Firestore.
