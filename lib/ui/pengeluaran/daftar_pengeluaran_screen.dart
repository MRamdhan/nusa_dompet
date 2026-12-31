import 'package:flutter/material.dart';

import '../../domain/models/pengeluaran.dart';
import 'form_pengeluaran_screen.dart';
import 'pengeluaran_view_model.dart';

String _rupiah(int angka) =>
    'Rp ${angka.toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+$)'), (m) => '${m[1]}.')}';

class DaftarPengeluaranScreen extends StatelessWidget {
  final PengeluaranViewModel model;
  const DaftarPengeluaranScreen({super.key, required this.model});

  void _form(BuildContext context, [Pengeluaran? item]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => FormPengeluaranScreen(model: model, item: item),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.account_balance_wallet_rounded,
              color: warna.primary,
              size: 30,
            ),
            const SizedBox(width: 8),
            const Text(
              'NusaDompet',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        elevation: 0,
        backgroundColor: warna.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
        onPressed: () => _form(context),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: model,
          builder: (context, _) {
            if (model.memuat) {
              return const Center(child: CircularProgressIndicator());
            }
            if (model.gagal) {
              return Center(
                child: TextButton(
                  onPressed: () => model.muat(model.filter),
                  child: const Text('Gagal membaca data. Coba lagi'),
                ),
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
              itemCount: model.daftar.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) return _ringkasan(context);
                final item = model.daftar[i - 1];
                return Dismissible(
                  key: ValueKey(item.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.all(20),
                    color: warna.errorContainer,
                    child: Icon(Icons.delete_outline, color: warna.error),
                  ),
                  onDismissed: (_) async {
                    try {
                      await model.hapus(item.id!);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Gagal menghapus pengeluaran'),
                          ),
                        );
                      }
                    }
                  },
                  child: _Baris(item: item, onTap: () => _form(context, item)),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _ringkasan(BuildContext context) {
    final warna = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              colors: [Color(0xff064639), Color(0xff00846a)],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total pengeluaran',
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
                  ),
                  const Icon(
                    Icons.trending_down_rounded,
                    color: Color(0xffffdf86),
                    size: 28,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FittedBox(
                child: Text(
                  _rupiah(model.total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '${model.daftar.length} transaksi  •  ${model.filter ?? "Semua kategori"}',
                style: const TextStyle(color: Color(0xffcbf5e8)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text(
          'Riwayat pengeluaran',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final kategori in [null, ...Pengeluaran.kategoriList])
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    labelPadding: const EdgeInsets.symmetric(horizontal: 2),
                    label: Text(kategori ?? 'Semua'),
                    showCheckmark: false,
                    selected: model.filter == kategori,
                    selectedColor: warna.primary,
                    labelStyle: TextStyle(
                      color: model.filter == kategori
                          ? Colors.white
                          : warna.onSurface,
                    ),
                    shape: const StadiumBorder(),
                    side: BorderSide.none,
                    onSelected: (_) => model.muat(kategori),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (model.daftar.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.only(top: 48),
              child: Text('Belum ada pengeluaran.'),
            ),
          ),
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  final Pengeluaran item;
  final VoidCallback onTap;
  const _Baris({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final (ikon, warna) = switch (item.kategori) {
      'Makan' => (Icons.restaurant_rounded, const Color(0xffbc590c)),
      'Transport' => (Icons.directions_bus_rounded, const Color(0xff2865bd)),
      'Kuliah' => (Icons.school_rounded, const Color(0xff744bb6)),
      _ => (Icons.shopping_bag_rounded, const Color(0xff007b64)),
    };
    final t = item.tanggal;
    const bulan = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: warna.withValues(alpha: .1),
                child: Icon(ikon, color: warna),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.keterangan,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      '${item.kategori} • ${item.metodeBayar}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      child: Text(
                        _rupiah(item.nominal),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Text(
                      '${t.day} ${bulan[t.month - 1]} ${t.year}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
