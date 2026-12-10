
class Pesanan {
  final int? id;
  final int pelangganId;
  final String kodePesanan;
  final String tanggalMasuk;
  final String? estimasiSelesai;
  final String statusPesanan;
  final String? catatan;
  final double totalBiaya;

  Pesanan({
    this.id,
    required this.pelangganId,
    required this.kodePesanan,
    required this.tanggalMasuk,
    this.estimasiSelesai,
    required this.statusPesanan,
    this.catatan,
    required this.totalBiaya,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pelanggan_id': pelangganId,
    'kode_pesanan': kodePesanan,
    'tanggal_masuk': tanggalMasuk,
    'estimasi_selesai': estimasiSelesai,
    'status_pesanan': statusPesanan,
    'catatan': catatan,
    'total_biaya': totalBiaya,
  };

  factory Pesanan.fromMap(Map<String, dynamic> map) {
    return Pesanan(
      id: map['id'],
      pelangganId: map['pelanggan_id'],
      kodePesanan: map['kode_pesanan'],
      tanggalMasuk: map['tanggal_masuk'],
      estimasiSelesai: map['estimasi_selesai'],
      statusPesanan: map['status_pesanan'],
      catatan: map['catatan'],
      totalBiaya: (map['total_biaya'] as num).toDouble(),
    );
  }
}
