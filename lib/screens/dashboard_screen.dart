
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../providers/pesanan_provider.dart';
import '../providers/pembayaran_provider.dart';
import '../models/pesanan.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String formatRupiah(double nominal) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(nominal);
  }

  bool tanggalHariIni(String tanggal) {
    final date = DateTime.tryParse(tanggal);
    final now = DateTime.now();

    if (date == null) return false;

    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  Widget build(BuildContext context) {
    final pesananProvider = context.watch<PesananProvider>();
    final pembayaranProvider = context.watch<PembayaranProvider>();

    final daftarPesanan = pesananProvider.daftarPesanan;
    final daftarPembayaran = pembayaranProvider.daftarPembayaran;

    // Menghitung pendapatan hari ini
    double pendapatanHariIni = 0;

    for (final pembayaran in daftarPembayaran) {
      if (tanggalHariIni(pembayaran.tanggalBayar)) {
        pendapatanHariIni += pembayaran.jumlahBayar;
      }
    }

    // Menghitung jumlah pesanan berdasarkan status
    final jumlahPesanan = daftarPesanan.length;

    final sedangDiproses = daftarPesanan
        .where((p) => p.statusPesanan == 'Sedang Diproses')
        .length;

    final pesananSelesai = daftarPesanan
        .where((p) => p.statusPesanan == 'Selesai')
        .length;

    // Menghitung pesanan yang belum lunas
    int belumLunas = 0;

    for (final pesanan in daftarPesanan) {
      double sudahDibayar = 0;

      for (final pembayaran in daftarPembayaran) {
        if (pembayaran.pesananId == pesanan.id) {
          sudahDibayar += pembayaran.jumlahBayar;
        }
      }

      if (sudahDibayar < pesanan.totalBiaya) {
        belumLunas++;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HawaLaundry',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await pesananProvider.loadPesanan();
          await pembayaranProvider.loadPembayaran();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sapaan
              const Text(
                'Selamat Datang!',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFE91E63),
                ),
              ),

              const SizedBox(height: 5),

              Text(
                DateFormat(
                  'EEEE, dd MMMM yyyy',
                  'id_ID',
                ).format(DateTime.now()),
                style: const TextStyle(color: Colors.grey),
              ),

              const SizedBox(height: 22),

              // Kartu pendapatan
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFFE91E63),
                      Color(0xFFFF80AB),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.account_balance_wallet,
                            color: Colors.white),
                        SizedBox(width: 8),
                        Text(
                          'Pendapatan Hari Ini',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      formatRupiah(pendapatanHariIni),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Ringkasan Pesanan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 14),

              // Ringkasan pesanan
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.35,
                children: [
                  _buildCard(
                    'Total Pesanan',
                    jumlahPesanan.toString(),
                    Icons.receipt_long,
                  ),
                  _buildCard(
                    'Sedang Diproses',
                    sedangDiproses.toString(),
                    Icons.local_laundry_service,
                  ),
                  _buildCard(
                    'Pesanan Selesai',
                    pesananSelesai.toString(),
                    Icons.check_circle_outline,
                  ),
                  _buildCard(
                    'Belum Lunas',
                    belumLunas.toString(),
                    Icons.pending_actions,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const Text(
                'Pesanan Terbaru',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (pesananProvider.isLoading)
                const Center(child: CircularProgressIndicator())
              else if (daftarPesanan.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 40,
                        color: Color(0xFFFF80AB),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Belum ada pesanan',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                )
              else
                ...daftarPesanan.reversed.take(5).map(
                  (pesanan) => _buildPesananItem(pesanan),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard(String judul, String nilai, IconData ikon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(ikon, color: const Color(0xFFE91E63), size: 27),
          Text(
            nilai,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE91E63),
            ),
          ),
          Text(
            judul,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPesananItem(Pesanan pesanan) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: Color(0xFFFCE4EC),
            child: Icon(
              Icons.local_laundry_service,
              color: Color(0xFFE91E63),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pesanan.kodePesanan,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  pesanan.statusPesanan,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
