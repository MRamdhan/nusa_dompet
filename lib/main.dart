import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'data/services/pengeluaran_database.dart';
import 'ui/pengeluaran/daftar_pengeluaran_screen.dart';
import 'ui/pengeluaran/pengeluaran_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;
  final db = await PengeluaranDatabase.buka(
    path: kIsWeb ? 'nusa_dompet.db' : null,
  );
  runApp(NusaDompet(model: PengeluaranViewModel(db)..muat()));
}

class NusaDompet extends StatelessWidget {
  final PengeluaranViewModel model;
  const NusaDompet({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    const hijau = Color(0xff006c58);
    const latar = Color(0xfff6f8f7);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'NusaDompet',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: hijau,
          primary: hijau,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: latar,
        appBarTheme: const AppBarTheme(
          backgroundColor: latar,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: const BorderSide(color: Color(0xffd5dfdb)),
          ),
        ),
      ),
      home: DaftarPengeluaranScreen(model: model),
    );
  }
}
