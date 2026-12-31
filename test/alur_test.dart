import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nusa_dompet/data/services/pengeluaran_database.dart';
import 'package:nusa_dompet/domain/models/pengeluaran.dart';
import 'package:nusa_dompet/main.dart';
import 'package:nusa_dompet/ui/pengeluaran/pengeluaran_view_model.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfiNoIsolate;
  const dokumentasi = bool.fromEnvironment('SCREENSHOTS');
  testWidgets('Tambah, validasi, ubah, filter, buka ulang dan hapus', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(412, 840);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final dir = Directory.systemTemp.createTempSync('nusa_alur_');
    final path = p.join(dir.path, 'uji.db');
    var db = (await tester.runAsync(
      () => PengeluaranDatabase.buka(path: path),
    ))!;
    addTearDown(() async {
      await db.tutup();
      await dir.delete(recursive: true);
    });
    if (dokumentasi) {
      await tester.runAsync(() async {
        final fonts = p.join(
          Platform.environment['FLUTTER_ROOT']!,
          'bin/cache/artifacts/material_fonts',
        );
        for (final entry in {
          'Roboto': [
            'roboto-regular.ttf',
            'roboto-medium.ttf',
            'roboto-bold.ttf',
          ],
          'MaterialIcons': ['materialicons-regular.otf'],
        }.entries) {
          final loader = FontLoader(entry.key);
          for (final file in entry.value) {
            loader.addFont(
              File(p.join(fonts, file))
                  .readAsBytes()
                  .then((b) => ByteData.sublistView(b)),
            );
          }
          await loader.load();
        }
      });
    }
    final key = GlobalKey();
    Future<void> tampil() async {
      final model = PengeluaranViewModel(db);
      await tester.runAsync(() => model.muat());
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: NusaDompet(model: model),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> foto(String nama) async {
      if (!dokumentasi) return;
      await tester.runAsync(() async {
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory('docs').create();
        await File('docs/$nama.png').writeAsBytes(bytes!.buffer.asUint8List());
        image.dispose();
      });
    }

    Future<void> klik(String teks) async {
      await tester.tap(find.text(teks).last);
      await tester.pumpAndSettle();
    }

    await tester.runAsync(() async {
      for (final (nama, nilai, kategori, metode, hari) in [
        ('Bus kampus', 5000, 'Transport', 'Kartu', 1),
        ('Modul kuliah', 25000, 'Kuliah', 'Transfer', 2),
        ('Air mineral', 4000, 'Makan', 'Tunai', 3),
        ('Laundry', 16000, 'Lainnya', 'QRIS', 4),
      ]) {
        await db.tambah(
          Pengeluaran(
            keterangan: nama,
            nominal: nilai,
            kategori: kategori,
            metodeBayar: metode,
            tanggal: DateTime(2026, 1, hari),
          ),
        );
      }
    });
    await tampil();
    await klik('Tambah');
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.last, '0');
    await klik('Simpan pengeluaran');
    expect(find.text('Isi keterangan'), findsOneWidget);
    expect(find.text('Masukkan angka bulat lebih dari 0'), findsOneWidget);
    await tester.enterText(fields.first, 'Nasi ayam');
    await tester.enterText(fields.last, '15000');
    await klik('Tunai');
    await klik('QRIS');
    await klik('Simpan pengeluaran');
    expect(find.text('Rp 65.000'), findsOneWidget);
    await klik('Tambah');
    await foto('tambah');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await klik('Nasi ayam');
    await foto('ubah');
    await tester.enterText(fields.last, '18000');
    await klik('Simpan perubahan');
    await klik('Makan');
    expect(find.text('Rp 22.000'), findsOneWidget);
    expect(find.text('Laundry'), findsNothing);
    await klik('Semua');
    expect(find.text('Rp 68.000'), findsOneWidget);
    await foto('sebelum');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      await db.tutup();
      db = await PengeluaranDatabase.buka(path: path);
    });
    await tampil();
    expect(find.text('Rp 68.000'), findsOneWidget);
    expect(find.text('Makan • QRIS'), findsOneWidget);
    await foto('sesudah');
    await tester.drag(find.text('Nasi ayam'), const Offset(-350, 0));
    await tester.pumpAndSettle();
    expect(find.text('Nasi ayam'), findsNothing);
    expect(find.text('Rp 50.000'), findsOneWidget);
    expect((await tester.runAsync(() => db.ambilSemua()))!.length, 4);
  });
}
