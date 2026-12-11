
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/pesanan.dart';
import '../models/detail_pesanan.dart';
import '../models/pembayaran.dart';

class NotaScreen extends StatelessWidget {
  final Pesanan pesanan;
  final String namaPelanggan;
  final String noHp;
  final List<DetailPesanan> daftarDetail;
  final List<Pembayaran> daftarPembayaran;
  final String statusPesanan;

  NotaScreen({
    super.key,
    required this.pesanan,
    required this.namaPelanggan,
    required this.noHp,
    required this.daftarDetail,
    required this.daftarPembayaran,
    required this.statusPesanan,
  });

  final Color pink = const Color(0xFFE91E63);

  final NumberFormat rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  double get totalDibayar {
    return daftarPembayaran.fold(
      0,
      (total, item) => total + item.jumlahBayar,
    );
  }

  double get sisaTagihan {
    final sisa = pesanan.totalBiaya - totalDibayar;
    return sisa > 0 ? sisa : 0;
  }

  String formatTanggal(String tanggal) {
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID')
          .format(DateTime.parse(tanggal));
    } catch (_) {
      return tanggal;
    }
  }

  String namaBarang(DetailPesanan item) {
    if (item.kategori == 'Kiloan') {
      return '${item.jenisLayanan ?? 'Laundry'} '
          '${item.jenisPengerjaan ?? ''}'.trim();
    }

    return '${item.jenisBarang}'
        '${item.ukuran == null ? '' : ' (${item.ukuran})'}';
  }

  String jumlahBarang(DetailPesanan item) {
    if (item.kategori == 'Kiloan') {
      return '${item.beratKg} kg';
    }

    return '${item.jumlah} buah';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        title: const Text(
          'Nota Digital',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        foregroundColor: pink,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.pink.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // LOGO DAN IDENTITAS LAUNDRY
              Center(
                child: Column(
                  children: [
                    Image.asset(
                      'assets/images/hawalaundry_logo.webp.png',
                      width: 110,
                      height: 90,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'HawaLaundry',
                      style: TextStyle(
                        color: pink,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Laundry Bersih, Wangi, dan Terpercaya',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black54,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Divider(color: pink.withValues(alpha: 0.5)),

              const Center(
                child: Text(
                  'NOTA PEMBAYARAN',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // INFORMASI PESANAN
              _baris('Kode Pesanan', pesanan.kodePesanan),
              _baris(
                'Tanggal Masuk',
                formatTanggal(pesanan.tanggalMasuk),
              ),
              _baris(
                'Estimasi Selesai',
                pesanan.estimasiSelesai == null
                    ? '-'
                    : formatTanggal(pesanan.estimasiSelesai!),
              ),

              const SizedBox(height: 12),
              const Divider(),

              // INFORMASI PELANGGAN
              const Text(
                'INFORMASI PELANGGAN',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _baris('Nama', namaPelanggan),
              _baris('No. HP', noHp),

              const SizedBox(height: 12),
              const Divider(),

              // RINCIAN LAUNDRY
              const Text(
                'RINCIAN LAUNDRY',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),

              const Row(
                children: [
                  Expanded(
                    flex: 4,
                    child: Text(
                      'Barang / Layanan',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      'Jumlah',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      'Subtotal',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),

              const Divider(),

              ...daftarDetail.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 4,
                        child: Text(
                          namaBarang(item),
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          jumlahBarang(item),
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          rupiah.format(item.subtotal),
                          textAlign: TextAlign.end,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              const Divider(),

              // RINGKASAN BIAYA
              _baris(
                'TOTAL BIAYA',
                rupiah.format(pesanan.totalBiaya),
                tebal: true,
              ),

              const SizedBox(height: 12),

              _baris(
                'Total Dibayar',
                rupiah.format(totalDibayar),
              ),
              _baris(
                'Sisa Tagihan',
                rupiah.format(sisaTagihan),
                tebal: true,
              ),

              const SizedBox(height: 24),

              // UCAPAN TERIMA KASIH
              Center(
                child: Column(
                  children: [
                    const Text(
                      'Terima kasih telah menggunakan',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12),
                    ),
                    Text(
                      'layanan HawaLaundry ',
                      style: TextStyle(
                        color: pink,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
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

  Widget _baris(
    String label,
    String nilai, {
    bool tebal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              nilai,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
