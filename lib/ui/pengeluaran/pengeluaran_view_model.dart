import 'package:flutter/foundation.dart';

import '../../data/services/pengeluaran_database.dart';
import '../../domain/models/pengeluaran.dart';

class PengeluaranViewModel extends ChangeNotifier {
  final PengeluaranDatabase db;
  PengeluaranViewModel(this.db);

  List<Pengeluaran> daftar = [];
  String? filter;
  bool memuat = true;
  bool gagal = false;
  int _permintaan = 0;

  int get total => daftar.fold(0, (jumlah, item) => jumlah + item.nominal);

  Future<void> muat([String? kategori]) async {
    final nomor = ++_permintaan;
    try {
      final hasil = await db.ambilSemua(kategori: kategori);
      if (nomor != _permintaan) return;
      daftar = hasil;
      filter = kategori;
      gagal = false;
    } catch (_) {
      gagal = true;
    } finally {
      if (nomor == _permintaan) {
        memuat = false;
        notifyListeners();
      }
    }
  }

  Future<void> simpan(Pengeluaran item) async {
    if (item.id == null) {
      await db.tambah(item);
    } else {
      await db.ubah(item);
    }
    await muat(filter == item.kategori ? filter : null);
  }

  Future<void> hapus(int id) async {
    daftar.removeWhere((item) => item.id == id);
    notifyListeners();
    try {
      await db.hapus(id);
    } finally {
      await muat(filter);
    }
  }
}
