class Pengeluaran {
  static const kategoriList = ['Makan', 'Transport', 'Kuliah', 'Lainnya'];
  static const metodeList = ['Tunai', 'QRIS', 'Transfer', 'Kartu'];

  final int? id;
  final String keterangan;
  final int nominal;
  final String kategori;
  final DateTime tanggal;
  final String metodeBayar;

  const Pengeluaran({
    this.id,
    required this.keterangan,
    required this.nominal,
    required this.kategori,
    required this.tanggal,
    this.metodeBayar = 'Tunai',
  });

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'keterangan': keterangan,
    'nominal': nominal,
    'kategori': kategori,
    'tanggal': tanggal.toIso8601String(),
    'metode_bayar': metodeBayar,
  };

  factory Pengeluaran.fromMap(Map<String, Object?> map) => Pengeluaran(
    id: map['id'] as int,
    keterangan: map['keterangan'] as String,
    nominal: map['nominal'] as int,
    kategori: map['kategori'] as String,
    tanggal: DateTime.parse(map['tanggal'] as String),
    metodeBayar: map['metode_bayar'] as String? ?? 'Tunai',
  );
}
