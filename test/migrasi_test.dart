import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_dompet/data/services/pengeluaran_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('Migrasi v1 ke v2 mempertahankan data dan mengisi Tunai', () async {
    // Database :memory: hilang ketika koneksi ditutup.
    final dir = await Directory.systemTemp.createTemp('nusa_migrasi_');
    addTearDown(() => dir.delete(recursive: true));
    final path = p.join(dir.path, 'lama.db');
    final lama = await openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
      CREATE TABLE pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        keterangan TEXT NOT NULL, nominal INTEGER NOT NULL,
        kategori TEXT NOT NULL, tanggal TEXT NOT NULL
      )
    '''),
    );
    final data = {
      'keterangan': 'Buku',
      'nominal': 35000,
      'kategori': 'Kuliah',
      'tanggal': DateTime(2026, 1, 1).toIso8601String(),
    };
    final id = await lama.insert('pengeluaran', data);
    await lama.close();

    final baru = await PengeluaranDatabase.buka(path: path);
    addTearDown(baru.tutup);
    final hasil = (await baru.ambilSemua()).single;
    expect(hasil.toMap(), {...data, 'id': id, 'metode_bayar': 'Tunai'});
    final db = await openDatabase(path);
    expect(await db.getVersion(), 2);
    expect((await db.query('pengeluaran')).single['metode_bayar'], 'Tunai');
  });
}
