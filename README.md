# NusaDompet

Aplikasi Flutter untuk mencatat pengeluaran mahasiswa secara offline. Android menggunakan `sqflite`. Di Chrome, `sqflite_common_ffi_web` menjalankan SQLite melalui WebAssembly dan menyimpan `nusa_dompet.db` di IndexedDB.

## Menjalankan aplikasi

Gunakan Flutter dengan Dart 3.13.4 atau lebih baru dalam seri 3.x. Jalankan dari folder `nusa_dompet`:

### Chrome

```sh
flutter pub get
flutter build web --no-web-resources-cdn
python -m http.server 8787 --bind 127.0.0.1 --directory build/web
```

Buka **http://127.0.0.1:8787/** di Chrome. Biarkan server lokal berjalan. Setelah build selesai, aplikasi dapat digunakan tanpa koneksi internet. File `web/sqlite3.wasm` dan `web/sqflite_sw.js` sudah disertakan. Untuk membuat ulang keduanya setelah memperbarui dependensi, gunakan `dart run sqflite_common_ffi_web:setup`.

Untuk menguji penyimpanan, tutup Chrome lalu buka lagi dengan **profil, alamat, dan port yang sama**. Jangan gunakan mode samaran. `localhost` dan `127.0.0.1` memiliki penyimpanan terpisah.

### Android

Siapkan Android SDK dan emulator atau HP dengan USB debugging aktif.

```sh
flutter pub get
flutter devices
flutter run -d <id-perangkat-android>
```

Ganti `<id-perangkat-android>` dengan ID dari `flutter devices`. Unduhan dependensi saat penyiapan awal memerlukan internet. Pencatatan dan pembacaan transaksi berjalan offline.

## Cara pakai

1. Tekan **Tambah**, isi keterangan dan nominal rupiah bulat lebih dari nol tanpa pemisah ribuan. Pilih kategori dan metode bayar, lalu simpan. Tanggal dicatat otomatis.
2. Pilih **Makan**, **Transport**, **Kuliah**, atau **Lainnya** untuk melihat subtotal dan transaksi kategori tersebut. Pilih **Semua** untuk kembali ke total keseluruhan.
3. Ketuk transaksi untuk mengubahnya. Tanggal transaksi asli dipertahankan.
4. Geser transaksi ke kiri untuk menghapusnya.

## Tampilan aplikasi

Screenshot diambil dari aplikasi yang berjalan di Google Chrome dengan ukuran tampilan 412 × 840.

### Form tambah dan ubah

<img src="docs/web-tambah.png" width="320" alt="Form tambah pengeluaran"> <img src="docs/web-ubah.png" width="320" alt="Form ubah pengeluaran">

### Daftar sebelum dan sesudah Chrome ditutup lalu dibuka kembali

Kiri: sebelum Chrome ditutup. Kanan: setelah Chrome dijalankan kembali dengan profil dan alamat yang sama. Kelima transaksi tetap ada dengan total **Rp68.000**, termasuk Nasi ayam yang nominalnya diubah dari Rp15.000 menjadi Rp18.000. Transaksi sementara yang dihapus dengan geser ke kiri tidak muncul kembali.

<img src="docs/web-sebelum.png" width="320" alt="Daftar sebelum menutup Chrome"> <img src="docs/web-sesudah.png" width="320" alt="Daftar sesudah membuka ulang Chrome">

### Filter kategori Makan

Dua transaksi tampil dengan subtotal **Rp22.000**.

<img src="docs/web-filter.png" width="320" alt="Filter kategori Makan">

## Database dan pengujian

`PengeluaranDatabase` membuat tabel `pengeluaran` versi 2 pada instalasi baru. Saat file versi 1 dibuka, `onUpgrade` menjalankan:

```sql
ALTER TABLE pengeluaran ADD COLUMN metode_bayar TEXT NOT NULL DEFAULT 'Tunai';
```

Transaksi lama mendapat metode **Tunai**. Transaksi baru dapat menggunakan Tunai, QRIS, Transfer, atau Kartu.

```sh
flutter analyze
flutter test
```

- `test/pengeluaran_database_test.dart`: empat tes CRUD menggunakan `sqflite_common_ffi` dan `inMemoryDatabasePath`, termasuk filter dan urutan tanggal.
- `test/migrasi_test.dart`: membuat file sementara versi 1, mengisi satu baris, menutupnya, lalu membuka versi 2 dan memeriksa data serta nilai `Tunai` langsung di SQLite. File diperlukan karena database dalam memori hilang saat koneksi ditutup.
- `test/alur_test.dart`: menguji validasi, tambah, ubah, filter, total, pembukaan ulang database, dan geser untuk menghapus.

Untuk memperbarui gambar widget di `docs/`, jalankan `flutter test --dart-define=SCREENSHOTS=true -r expanded -j 1`.

### Hasil `flutter test`

Tangkapan layar log pengujian: enam tes lulus.

![Log flutter test](docs/flutter-test.png)
