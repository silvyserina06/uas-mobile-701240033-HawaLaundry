
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/pembayaran.dart';
import '../models/pengeluaran.dart';
import '../providers/pembayaran_provider.dart';
import '../providers/pengeluaran_provider.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final Color _pink = const Color(0xFFE91E63);
  final Color _pinkMuda = const Color(0xFFFCE4EC);

  String _filter = 'Bulan Ini';
  DateTime _tanggalDipilih = DateTime.now();

  final DateFormat _formatTanggal =
      DateFormat('dd MMM yyyy', 'id_ID');

  final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  DateTime _tanggalSaja(DateTime tanggal) {
    return DateTime(tanggal.year, tanggal.month, tanggal.day);
  }

  DateTime? _parseTanggal(String tanggal) {
    final hasilIso = DateTime.tryParse(tanggal);
    if (hasilIso != null) return _tanggalSaja(hasilIso);

    for (final pola in ['dd-MM-yyyy', 'dd/MM/yyyy']) {
      try {
        return _tanggalSaja(DateFormat(pola).parseStrict(tanggal));
      } catch (_) {}
    }

    return null;
  }

  DateTime get _awalPeriode {
    final tanggal = _tanggalSaja(_tanggalDipilih);

    if (_filter == 'Minggu Ini') {
      return tanggal.subtract(
        Duration(days: tanggal.weekday - 1),
      );
    }

    if (_filter == 'Bulan Ini') {
      return DateTime(tanggal.year, tanggal.month, 1);
    }

    return tanggal;
  }

  DateTime get _akhirPeriode {
    final tanggal = _tanggalSaja(_tanggalDipilih);

    if (_filter == 'Minggu Ini') {
      return _awalPeriode.add(const Duration(days: 6));
    }

    if (_filter == 'Bulan Ini') {
      return DateTime(tanggal.year, tanggal.month + 1, 0);
    }

    return tanggal;
  }

  bool _dalamPeriode(String tanggal) {
    final hasil = _parseTanggal(tanggal);
    if (hasil == null) return false;

    return !hasil.isBefore(_awalPeriode) &&
        !hasil.isAfter(_akhirPeriode);
  }

  String get _judulPeriode {
    if (_filter == 'Bulan Ini') {
      return DateFormat('MMMM yyyy', 'id_ID')
          .format(_tanggalDipilih);
    }

    if (_filter == 'Minggu Ini') {
      return '${_formatTanggal.format(_awalPeriode)} - '
          '${_formatTanggal.format(_akhirPeriode)}';
    }

    return _formatTanggal.format(_tanggalDipilih);
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: _pink,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil != null && mounted) {
      setState(() {
        _filter = 'Tanggal';
        _tanggalDipilih = hasil;
      });
    }
  }

  Future<void> _buatPdf({
    required double pemasukan,
    required double pengeluaran,
    required double keuntungan,
    required int jumlahPembayaran,
    required int jumlahPengeluaran,
  }) async {
    final dokumen = pw.Document();

    dokumen.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'HAWALAUNDRY',
                      style: pw.TextStyle(
                        fontSize: 22,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColor.fromInt(0xFFE91E63),
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text(
                      'LAPORAN KEUANGAN',
                      style: pw.TextStyle(
                        fontSize: 14,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 5),
                    pw.Text('Periode: $_judulPeriode'),
                  ],
                ),
              ),
              pw.SizedBox(height: 25),
              pw.Divider(),
              pw.SizedBox(height: 15),
              pw.Text(
                'Ringkasan Keuangan',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 12),

              // Tabel ringkasan keuangan
              pw.TableHelper.fromTextArray(
                headers: ['Keterangan', 'Jumlah'],
                data: [
                  ['Total Pemasukan', _rupiah.format(pemasukan)],
                  ['Total Pengeluaran', _rupiah.format(pengeluaran)],
                  ['Keuntungan Bersih', _rupiah.format(keuntungan)],
                ],
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.white,
                ),
                headerDecoration: const pw.BoxDecoration(
                  color: PdfColor.fromInt(0xFFE91E63),
                ),
                cellPadding: const pw.EdgeInsets.all(10),
                border: pw.TableBorder.all(
                  color: PdfColors.grey300,
                ),
              ),

              pw.SizedBox(height: 25),
              pw.Text(
                'Informasi Transaksi',
                style: pw.TextStyle(
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 10),
              pw.Bullet(
                text: 'Jumlah pembayaran diterima: $jumlahPembayaran transaksi',
              ),
              pw.Bullet(
                text: 'Jumlah pengeluaran: $jumlahPengeluaran transaksi',
              ),
              pw.SizedBox(height: 30),
              pw.Divider(),
              pw.SizedBox(height: 8),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text(
                  'Dicetak pada: ${_formatTanggal.format(DateTime.now())}',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => dokumen.save(),
      name: 'Laporan_HawaLaundry.pdf',
    );
  }

  Widget _kartuRingkasan({
    required String judul,
    required String nominal,
    required IconData ikon,
    required Color warna,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(ikon, color: warna, size: 21),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            judul,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 5),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              nominal,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _grafikKeuangan(
    double pemasukan,
    double pengeluaran,
  ) {
    final maksimum = [
      pemasukan,
      pengeluaran,
      1.0,
    ].reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Perbandingan Keuangan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Pemasukan dan pengeluaran pada periode terpilih',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 165,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _batangGrafik(
                    'Pemasukan',
                    pemasukan,
                    maksimum,
                    const Color(0xFFE91E63),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _batangGrafik(
                    'Pengeluaran',
                    pengeluaran,
                    maksimum,
                    const Color(0xFFFFB74D),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _legenda(
                'Pemasukan',
                const Color(0xFFE91E63),
              ),
              const SizedBox(width: 20),
              _legenda(
                'Pengeluaran',
                const Color(0xFFFFB74D),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _batangGrafik(
    String judul,
    double nilai,
    double maksimum,
    Color warna,
  ) {
    final tinggi = nilai == 0
        ? 0.0
        : (nilai / maksimum * 100)
            .clamp(5.0, 100.0)
            .toDouble();

    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(
          _rupiah.format(nilai),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          height: tinggi,
          width: 48,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          judul,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }

  Widget _legenda(String judul, Color warna) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: warna,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          judul,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    );
  }

  Widget _bagianJudul(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        judul,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8FA),
      appBar: AppBar(
        title: const Text(
          'Laporan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer2<PembayaranProvider, PengeluaranProvider>(
        builder: (context, pembayaranProvider, pengeluaranProvider, child) {
          final List<Pembayaran> pembayaran = pembayaranProvider
              .daftarPembayaran
              .where((item) => _dalamPeriode(item.tanggalBayar))
              .toList();

          final List<Pengeluaran> pengeluaran = pengeluaranProvider
              .daftarPengeluaran
              .where((item) => _dalamPeriode(item.tanggal))
              .toList();

          final totalPemasukan = pembayaran.fold<double>(
            0,
            (total, item) => total + item.jumlahBayar,
          );

          final totalPengeluaran = pengeluaran.fold<double>(
            0,
            (total, item) => total + item.nominal,
          );

          final keuntungan = totalPemasukan - totalPengeluaran;

          return RefreshIndicator(
            color: _pink,
            onRefresh: () async {
              await Future.wait([
                pembayaranProvider.loadPembayaran(),
                pengeluaranProvider.loadPengeluaran(),
              ]);
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: _pinkMuda,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Periode Laporan',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'Hari Ini',
                          'Minggu Ini',
                          'Bulan Ini',
                        ].map((pilihan) {
                          final aktif = _filter == pilihan;

                          return ChoiceChip(
                            label: Text(pilihan),
                            selected: aktif,
                            selectedColor: _pink,
                            backgroundColor: Colors.white,
                            labelStyle: TextStyle(
                              color: aktif ? Colors.white : _pink,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                            onSelected: (_) {
                              setState(() {
                                _filter = pilihan;
                                _tanggalDipilih = DateTime.now();
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton.icon(
                        onPressed: _pilihTanggal,
                        icon: const Icon(Icons.calendar_month),
                        label: Text(
                          _filter == 'Tanggal'
                              ? _formatTanggal.format(_tanggalDipilih)
                              : 'Pilih Tanggal',
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _pink,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: _pink.withValues(alpha: 0.4),
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Menampilkan: $_judulPeriode',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.pink.shade800,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),
                _bagianJudul('Ringkasan Keuangan'),

                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.45,
                  children: [
                    _kartuRingkasan(
                      judul: 'Pemasukan',
                      nominal: _rupiah.format(totalPemasukan),
                      ikon: Icons.trending_up,
                      warna: Colors.green,
                    ),
                    _kartuRingkasan(
                      judul: 'Pengeluaran',
                      nominal: _rupiah.format(totalPengeluaran),
                      ikon: Icons.trending_down,
                      warna: Colors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFE91E63),
                        Color(0xFFEC78A2),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keuntungan Bersih',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _rupiah.format(keuntungan),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        keuntungan < 0
                            ? 'Pengeluaran lebih besar dari pemasukan'
                            : 'Pemasukan dikurangi pengeluaran',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 22),
                _bagianJudul('Grafik Keuangan'),
                _grafikKeuangan(
                  totalPemasukan,
                  totalPengeluaran,
                ),

                const SizedBox(height: 24),

                SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      try {
                        await _buatPdf(
                          pemasukan: totalPemasukan,
                          pengeluaran: totalPengeluaran,
                          keuntungan: keuntungan,
                          jumlahPembayaran: pembayaran.length,
                          jumlahPengeluaran: pengeluaran.length,
                        );
                      } catch (e) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Gagal membuat laporan: $e'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text(
                      'Cetak / Simpan Laporan PDF',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _pink,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
              ],
            ),
          );
        },
      ),
    );
  }
}
