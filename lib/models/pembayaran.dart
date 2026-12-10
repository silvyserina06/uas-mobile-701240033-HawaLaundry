
class Pembayaran {
  final int? id;
  final int pesananId;
  final String tanggalBayar;
  final double jumlahBayar;
  final String metode;

  Pembayaran({
    this.id,
    required this.pesananId,
    required this.tanggalBayar,
    required this.jumlahBayar,
    required this.metode,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pesanan_id': pesananId,
    'tanggal_bayar': tanggalBayar,
    'jumlah_bayar': jumlahBayar,
    'metode': metode,
  };

  factory Pembayaran.fromMap(Map<String, dynamic> map) {
    return Pembayaran(
      id: map['id'],
      pesananId: map['pesanan_id'],
      tanggalBayar: map['tanggal_bayar'],
      jumlahBayar: (map['jumlah_bayar'] as num).toDouble(),
      metode: map['metode'],
    );
  }
}
