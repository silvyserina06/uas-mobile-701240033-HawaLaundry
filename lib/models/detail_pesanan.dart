
class DetailPesanan {
  final int? id;
  final int pesananId;
  final String kategori;
  final String jenisBarang;
  final String? ukuran;
  final String? jenisLayanan;
  final String? jenisPengerjaan;
  final double beratKg;
  final int jumlah;
  final double hargaSatuan;
  final double subtotal;

  DetailPesanan({
    this.id,
    required this.pesananId,
    required this.kategori,
    required this.jenisBarang,
    this.ukuran,
    this.jenisLayanan,
    this.jenisPengerjaan,
    this.beratKg = 0,
    this.jumlah = 1,
    required this.hargaSatuan,
    required this.subtotal,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'pesanan_id': pesananId,
    'kategori': kategori,
    'jenis_barang': jenisBarang,
    'ukuran': ukuran,
    'jenis_layanan': jenisLayanan,
    'jenis_pengerjaan': jenisPengerjaan,
    'berat_kg': beratKg,
    'jumlah': jumlah,
    'harga_satuan': hargaSatuan,
    'subtotal': subtotal,
  };

  factory DetailPesanan.fromMap(Map<String, dynamic> map) {
    return DetailPesanan(
      id: map['id'],
      pesananId: map['pesanan_id'],
      kategori: map['kategori'],
      jenisBarang: map['jenis_barang'],
      ukuran: map['ukuran'],
      jenisLayanan: map['jenis_layanan'],
      jenisPengerjaan: map['jenis_pengerjaan'],
      beratKg: (map['berat_kg'] as num).toDouble(),
      jumlah: map['jumlah'],
      hargaSatuan: (map['harga_satuan'] as num).toDouble(),
      subtotal: (map['subtotal'] as num).toDouble(),
    );
  }
}
