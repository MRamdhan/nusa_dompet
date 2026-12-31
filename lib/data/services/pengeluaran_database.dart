import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/models/pengeluaran.dart';

class PengeluaranDatabase {
  final Database _db;
  PengeluaranDatabase._(this._db);

  static Future<PengeluaranDatabase> buka({String? path}) async {
    final db = await openDatabase(
      path ?? p.join(await getDatabasesPath(), 'nusa_dompet.db'),
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pengeluaran (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            keterangan TEXT NOT NULL,
            nominal INTEGER NOT NULL CHECK(nominal > 0),
            kategori TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            metode_bayar TEXT NOT NULL DEFAULT 'Tunai'
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute(
            "ALTER TABLE pengeluaran ADD COLUMN metode_bayar TEXT NOT NULL DEFAULT 'Tunai'",
          );
        }
      },
    );
    return PengeluaranDatabase._(db);
  }

  Future<int> tambah(Pengeluaran item) =>
      _db.insert('pengeluaran', item.toMap());

  Future<List<Pengeluaran>> ambilSemua({String? kategori}) async {
    final rows = await _db.query(
      'pengeluaran',
      where: kategori == null ? null : 'kategori = ?',
      whereArgs: kategori == null ? null : [kategori],
      orderBy: 'tanggal DESC',
    );
    return rows.map(Pengeluaran.fromMap).toList();
  }

  Future<int> ubah(Pengeluaran item) => _db.update(
    'pengeluaran',
    item.toMap(),
    where: 'id = ?',
    whereArgs: [item.id!],
  );

  Future<int> hapus(int id) =>
      _db.delete('pengeluaran', where: 'id = ?', whereArgs: [id]);

  Future<void> tutup() => _db.close();
}
