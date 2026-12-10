
class Pengeluaran {
  final int? id;
  final String tanggal;
  final String keterangan;
  final double nominal;

  Pengeluaran({
    this.id,
    required this.tanggal,
    required this.keterangan,
    required this.nominal,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'tanggal': tanggal,
    'keterangan': keterangan,
    'nominal': nominal,
  };

  factory Pengeluaran.fromMap(Map<String, dynamic> map) {
    return Pengeluaran(
      id: map['id'],
      tanggal: map['tanggal'],
      keterangan: map['keterangan'],
      nominal: (map['nominal'] as num).toDouble(),
    );
  }
}
