import 'package:flutter/material.dart';

import '../../domain/models/pengeluaran.dart';
import 'pengeluaran_view_model.dart';

class FormPengeluaranScreen extends StatefulWidget {
  final PengeluaranViewModel model;
  final Pengeluaran? item;
  const FormPengeluaranScreen({super.key, required this.model, this.item});

  @override
  State<FormPengeluaranScreen> createState() => _FormPengeluaranScreenState();
}

class _FormPengeluaranScreenState extends State<FormPengeluaranScreen> {
  final _key = GlobalKey<FormState>();
  late String _keterangan;
  late int _nominal;
  late String _kategori = widget.item?.kategori ?? 'Makan';
  late String _metode = widget.item?.metodeBayar ?? 'Tunai';
  bool _sibuk = false;

  Future<void> _simpan() async {
    if (!_key.currentState!.validate()) return;
    _key.currentState!.save();
    setState(() => _sibuk = true);
    try {
      await widget.model.simpan(
        Pengeluaran(
          id: widget.item?.id,
          keterangan: _keterangan,
          nominal: _nominal,
          kategori: _kategori,
          metodeBayar: _metode,
          tanggal: widget.item?.tanggal ?? DateTime.now(),
        ),
      );
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _sibuk = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan pengeluaran')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(item == null ? 'Tambah pengeluaran' : 'Ubah pengeluaran'),
      ),
      body: SafeArea(
        child: Form(
          key: _key,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextFormField(
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  hintText: 'Contoh: Makan siang',
                  prefixIcon: Icon(Icons.notes),
                ),
                initialValue: item?.keterangan,
                textInputAction: TextInputAction.next,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Isi keterangan' : null,
                onSaved: (v) => _keterangan = v!.trim(),
              ),
              const SizedBox(height: 22),
              TextFormField(
                initialValue: item?.nominal.toString(),
                decoration: const InputDecoration(
                  labelText: 'Nominal',
                  prefixText: 'Rp ',
                  hintText: '15000',
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => (int.tryParse(v ?? '', radix: 10) ?? 0) <= 0
                    ? 'Masukkan angka bulat lebih dari 0'
                    : null,
                onSaved: (v) => _nominal = int.parse(v!, radix: 10),
              ),
              const SizedBox(height: 22),
              DropdownButtonFormField<String>(
                initialValue: _kategori,
                decoration: const InputDecoration(
                  labelText: 'Kategori',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: [
                  for (final k in Pengeluaran.kategoriList)
                    DropdownMenuItem(value: k, child: Text(k)),
                ],
                onChanged: (v) => _kategori = v!,
              ),
              const SizedBox(height: 22),
              DropdownButtonFormField<String>(
                initialValue: _metode,
                decoration: const InputDecoration(
                  labelText: 'Metode bayar',
                  prefixIcon: Icon(Icons.wallet_outlined),
                ),
                items: [
                  for (final m in Pengeluaran.metodeList)
                    DropdownMenuItem(value: m, child: Text(m)),
                ],
                onChanged: (v) => _metode = v!,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(54),
                ),
                icon: const Icon(Icons.check),
                label: Text(
                  item == null ? 'Simpan pengeluaran' : 'Simpan perubahan',
                ),
                onPressed: _sibuk ? null : _simpan,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
