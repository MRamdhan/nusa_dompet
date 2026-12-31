import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_dompet/data/services/pengeluaran_database.dart';
import 'package:nusa_dompet/domain/models/pengeluaran.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  late PengeluaranDatabase db;
  final makan = Pengeluaran(
    keterangan: 'Soto',
    nominal: 15000,
    kategori: 'Makan',
    tanggal: DateTime(2026, 1, 2),
    metodeBayar: 'QRIS',
  );
  final bus = Pengeluaran(
    keterangan: 'Bus',
    nominal: 4000,
    kategori: 'Transport',
    tanggal: DateTime(2026, 1, 1),
  );

  setUp(() async {
    db = await PengeluaranDatabase.buka(path: inMemoryDatabasePath);
  });
  tearDown(() => db.tutup());

  test('Tambah menghasilkan ID dan menyimpan semua kolom', () async {
    final id = await db.tambah(makan);
    expect(id, greaterThan(0));
    expect((await db.ambilSemua()).single.toMap(), {
      ...makan.toMap(),
      'id': id,
    });
  });

  test('Baca berdasarkan tanggal terbaru dan filter kategori', () async {
    await db.tambah(makan);
    await db.tambah(bus);
    expect((await db.ambilSemua()).map((e) => e.keterangan), ['Soto', 'Bus']);
    expect(
      (await db.ambilSemua(kategori: 'Transport')).single.keterangan,
      'Bus',
    );
    expect(await db.ambilSemua(kategori: 'Kuliah'), isEmpty);
  });

  test('Ubah hanya memengaruhi ID yang dipilih', () async {
    final id = await db.tambah(makan);
    await db.tambah(bus);
    final baru = Pengeluaran.fromMap({
      ...makan.toMap(),
      'id': id,
      'nominal': 20000,
      'metode_bayar': 'Tunai',
    });
    expect(await db.ubah(baru), 1);
    final hasil = await db.ambilSemua();
    expect(hasil.first.toMap(), baru.toMap());
    expect(hasil.last.nominal, bus.nominal);
  });

  test('Hapus menyisakan transaksi lain', () async {
    final id = await db.tambah(makan);
    await db.tambah(bus);
    expect(await db.hapus(id), 1);
    expect(await db.hapus(id), 0);
    expect((await db.ambilSemua()).single.keterangan, 'Bus');
  });
}
