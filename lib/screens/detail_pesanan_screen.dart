import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/pesanan.dart';
import '../models/detail_pesanan.dart';
import '../models/pembayaran.dart';
import '../providers/pesanan_provider.dart';
import '../providers/pembayaran_provider.dart';
import 'nota_screen.dart';

class DetailPesananScreen extends StatefulWidget {
  final Pesanan pesanan;
  final String namaPelanggan;
  final String noHp;

  const DetailPesananScreen({
    super.key,
    required this.pesanan,
    required this.namaPelanggan,
    required this.noHp,
  });

  @override
  State<DetailPesananScreen> createState() =>
      _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  final Color pink = const Color(0xFFE91E63);

  final NumberFormat rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  late Future<List<DetailPesanan>> _detailFuture;
  late Future<List<Pembayaran>> _pembayaranFuture;
  late String _statusPesanan;

  @override
  void initState() {
    super.initState();
    _statusPesanan = widget.pesanan.statusPesanan;
    _muatData();
  }

  void _muatData() {
    final id = widget.pesanan.id!;

    _detailFuture = context
        .read<PesananProvider>()
        .loadDetailPesanan(id);

    _pembayaranFuture = context
        .read<PembayaranProvider>()
        .loadPembayaranByPesanan(id);
  }

  Future<void> _refreshData() async {
    if (!mounted) return;

    final detailBaru = context
        .read<PesananProvider>()
        .loadDetailPesanan(widget.pesanan.id!);

    final pembayaranBaru = context
        .read<PembayaranProvider>()
        .loadPembayaranByPesanan(widget.pesanan.id!);

    setState(() {
      _detailFuture = detailBaru;
      _pembayaranFuture = pembayaranBaru;
    });

    await Future.wait([detailBaru, pembayaranBaru]);
  }

  String _formatTanggal(String tanggal) {
    try {
      return DateFormat('dd MMMM yyyy', 'id_ID')
          .format(DateTime.parse(tanggal));
    } catch (_) {
      return tanggal;
    }
  }

  double _totalDibayar(List<Pembayaran> pembayaran) {
    return pembayaran.fold(
      0,
      (total, item) => total + item.jumlahBayar,
    );
  }

  String _statusPembayaran(double totalDibayar) {
    if (totalDibayar <= 0) return 'Belum Dibayar';
    if (totalDibayar < widget.pesanan.totalBiaya) {
      return 'Belum Lunas';
    }
    return 'Lunas';
  }

  Color _warnaStatusPembayaran(String status) {
    switch (status) {
      case 'Lunas':
        return Colors.green;
      case 'Belum Lunas':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  Future<void> _ubahStatus() async {
    String status = _statusPesanan;

    final hasil = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Ubah Status Pesanan'),
              content: DropdownButtonFormField<String>(
                initialValue: status,
                decoration: const InputDecoration(
                  labelText: 'Status Pengerjaan',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Sedang Diproses',
                    child: Text('Sedang Diproses'),
                  ),
                  DropdownMenuItem(
                    value: 'Selesai',
                    child: Text('Selesai'),
                  ),
                  DropdownMenuItem(
                    value: 'Diambil',
                    child: Text('Diambil'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setDialogState(() {
                      status = value;
                    });
                  }
                },
              ),
              actions: [
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: pink,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () =>
                      Navigator.pop(dialogContext, status),
                  child: const Text('Simpan'),
                ),
              ],
            );
          },
        );
      },
    );

    if (hasil == null || !mounted) return;

    try {
      await context.read<PesananProvider>().ubahStatusPesanan(
        widget.pesanan.id!,
        hasil,
      );

      if (!mounted) return;

      setState(() {
        _statusPesanan = hasil;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Status pesanan berhasil diperbarui.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _tambahPembayaran(double totalDibayar) async {
    final sisaTagihan =
        widget.pesanan.totalBiaya - totalDibayar;

    final hasil = await showDialog<DataPembayaran>(
      context: context,
      barrierDismissible: false,
      builder: (_) => FormPembayaranDialog(
        sisaTagihan: sisaTagihan,
        rupiah: rupiah,
        pink: pink,
      ),
    );

    if (hasil == null || !mounted) return;

    final pembayaran = Pembayaran(
      pesananId: widget.pesanan.id!,
      tanggalBayar: DateFormat('yyyy-MM-dd')
          .format(DateTime.now()),
      jumlahBayar: hasil.jumlah,
      metode: hasil.metode,
    );

    try {
      await context
          .read<PembayaranProvider>()
          .tambahPembayaran(pembayaran);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pembayaran: $e'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!mounted) return;

    try {
      await context
          .read<PembayaranProvider>()
          .loadPembayaran();

      if (!mounted) return;

      await _refreshData();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pembayaran berhasil disimpan.'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pembayaran tersimpan, tetapi tampilan belum diperbarui.',
          ),
          backgroundColor: Colors.orange,
        ),
      );

      debugPrint('Gagal memperbarui tampilan: $e');
    }
  }

  // Membuka halaman Nota Digital.
  Future<void> _lihatNota() async {
    try {
      final hasil = await Future.wait([
        context
            .read<PesananProvider>()
            .loadDetailPesanan(widget.pesanan.id!),
        context
            .read<PembayaranProvider>()
            .loadPembayaranByPesanan(widget.pesanan.id!),
      ]);

      if (!mounted) return;

      final daftarDetail = hasil[0] as List<DetailPesanan>;
      final daftarPembayaran = hasil[1] as List<Pembayaran>;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => NotaScreen(
            pesanan: widget.pesanan,
            namaPelanggan: widget.namaPelanggan,
            noHp: widget.noHp,
            daftarDetail: daftarDetail,
            daftarPembayaran: daftarPembayaran,
            statusPesanan: _statusPesanan,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal membuka nota: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _hapusPesanan() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Pesanan?'),
          content: const Text(
            'Pesanan ini akan dihapus beserta rincian dan '
            'riwayat pembayarannya. Tindakan ini tidak '
            'dapat dibatalkan.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (konfirmasi != true || !mounted) return;

    try {
      await context
          .read<PesananProvider>()
          .hapusPesanan(widget.pesanan.id!);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menghapus pesanan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _judulBagian(String judul) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        judul,
        style: TextStyle(
          color: pink,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _barisInfo(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(color: Colors.black54),
            ),
          ),
          const Text(': '),
          Expanded(
            flex: 6,
            child: Text(
              nilai,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartu({required Widget child}) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 18),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    );
  }

  Widget _rincianLaundry() {
    return FutureBuilder<List<DetailPesanan>>(
      future: _detailFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Text('Gagal memuat rincian laundry.');
        }

        final daftarDetail = snapshot.data ?? [];

        if (daftarDetail.isEmpty) {
          return const Text('Belum ada rincian laundry.');
        }

        return _kartu(
          child: Column(
            children: [
              ...List.generate(daftarDetail.length, (index) {
                final item = daftarDetail[index];

                final namaBarang = item.kategori == 'Kiloan'
                    ? '${item.jenisLayanan ?? 'Laundry'} '
                        '${item.jenisPengerjaan ?? ''}'
                    : '${item.jenisBarang}'
                        '${item.ukuran == null ? '' : ' (${item.ukuran})'}';

                final jumlah = item.kategori == 'Kiloan'
                    ? '${item.beratKg} kg'
                    : '${item.jumlah} buah';

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        namaBarang,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '$jumlah × '
                              '${rupiah.format(item.hargaSatuan)}',
                              style: const TextStyle(
                                color: Colors.black54,
                              ),
                            ),
                          ),
                          Text(
                            rupiah.format(item.subtotal),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      if (index != daftarDetail.length - 1)
                        const Divider(),
                    ],
                  ),
                );
              }),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Biaya',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    rupiah.format(widget.pesanan.totalBiaya),
                    style: TextStyle(
                      color: pink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _riwayatPembayaran() {
    return FutureBuilder<List<Pembayaran>>(
      future: _pembayaranFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return const Text('Gagal memuat riwayat pembayaran.');
        }

        final daftarBayar = snapshot.data ?? [];
        final totalDibayar = _totalDibayar(daftarBayar);
        final sisaTagihan =
            widget.pesanan.totalBiaya - totalDibayar;
        final status = _statusPembayaran(totalDibayar);

        return _kartu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Status Pembayaran'),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: _warnaStatusPembayaran(status)
                          .withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: _warnaStatusPembayaran(status),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _barisInfo(
                'Total Dibayar',
                rupiah.format(totalDibayar),
              ),
              _barisInfo(
                'Sisa Tagihan',
                rupiah.format(
                  sisaTagihan > 0 ? sisaTagihan : 0,
                ),
              ),
              const Divider(height: 24),
              if (daftarBayar.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(12),
                    child: Text(
                      'Belum ada pembayaran.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                ...daftarBayar.map((item) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFFFE4EF),
                      child: Icon(
                        Icons.payments_outlined,
                        color: pink,
                      ),
                    ),
                    title: Text(
                      rupiah.format(item.jumlahBayar),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      '${_formatTanggal(item.tanggalBayar)}'
                      ' • ${item.metode}',
                    ),
                  );
                }),
              const SizedBox(height: 8),
              if (sisaTagihan > 0)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () =>
                        _tambahPembayaran(totalDibayar),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Pembayaran'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: pink,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.all(14),
                    ),
                  ),
                )
              else
                const Center(
                  child: Text(
                    'Pembayaran sudah lunas.',
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: pink,
        title: const Text(
          'Detail Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: _hapusPesanan,
            tooltip: 'Hapus Pesanan',
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _judulBagian('Informasi Pesanan'),
            _kartu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.pesanan.kodePesanan,
                    style: TextStyle(
                      color: pink,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _barisInfo(
                    'Tanggal Masuk',
                    _formatTanggal(widget.pesanan.tanggalMasuk),
                  ),
                  _barisInfo(
                    'Estimasi Selesai',
                    widget.pesanan.estimasiSelesai == null
                        ? '-'
                        : _formatTanggal(
                            widget.pesanan.estimasiSelesai!,
                          ),
                  ),
                  _barisInfo('Status Pengerjaan', _statusPesanan),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _ubahStatus,
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Ubah Status'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: pink,
                        side: BorderSide(color: pink),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _judulBagian('Informasi Pelanggan'),
            _kartu(
              child: Column(
                children: [
                  _barisInfo('Nama', widget.namaPelanggan),
                  _barisInfo('No. HP', widget.noHp),
                  _barisInfo(
                    'Catatan',
                    widget.pesanan.catatan ?? '-',
                  ),
                ],
              ),
            ),
            _judulBagian('Rincian Laundry'),
            _rincianLaundry(),
            _judulBagian('Riwayat Pembayaran'),
            _riwayatPembayaran(),

            // Tombol Nota Digital dipindahkan ke bagian paling bawah.
            const SizedBox(height: 4),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _lihatNota,
                icon: const Icon(Icons.receipt_long_outlined),
                label: const Text('Lihat Nota Digital'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

// Data hasil dari dialog pembayaran.
class DataPembayaran {
  final double jumlah;
  final String metode;

  const DataPembayaran({
    required this.jumlah,
    required this.metode,
  });
}

// Form pembayaran.
class FormPembayaranDialog extends StatefulWidget {
  final double sisaTagihan;
  final NumberFormat rupiah;
  final Color pink;

  const FormPembayaranDialog({
    super.key,
    required this.sisaTagihan,
    required this.rupiah,
    required this.pink,
  });

  @override
  State<FormPembayaranDialog> createState() =>
      _FormPembayaranDialogState();
}

class _FormPembayaranDialogState
    extends State<FormPembayaranDialog> {
  final TextEditingController _jumlahController =
      TextEditingController();

  String _metode = 'Tunai';
  String? _pesanError;

  @override
  void dispose() {
    _jumlahController.dispose();
    super.dispose();
  }

  void _simpan() {
    final nilai = double.tryParse(
      _jumlahController.text.trim().replaceAll(',', '.'),
    );

    if (nilai == null || nilai <= 0) {
      setState(() {
        _pesanError = 'Masukkan jumlah pembayaran yang valid.';
      });
      return;
    }

    if (nilai > widget.sisaTagihan) {
      setState(() {
        _pesanError = 'Pembayaran melebihi sisa tagihan.';
      });
      return;
    }

    Navigator.of(context).pop(
      DataPembayaran(
        jumlah: nilai,
        metode: _metode,
      ),
    );
  }

  Widget _informasiTransfer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF0F5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.pink.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance, color: widget.pink),
              const SizedBox(width: 8),
              const Text(
                'Rekening SeaBank',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Nama Rekening',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 3),
          const Text(
            'HawaLaundry',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          const Text(
            'Nomor Rekening',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 3),
          const SelectableText(
            '901234567890',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Silakan transfer ke rekening di atas. '
            'Pastikan admin sudah mengecek uang masuk.',
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _informasiQRIS() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.pink.withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        children: [
          Text(
            'QRIS HawaLaundry',
            style: TextStyle(
              color: widget.pink,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF0F5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.pink.shade100),
            ),
            child: Icon(
              Icons.qr_code_2,
              size: 155,
              color: widget.pink,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'QRIS DEMO',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Ini hanya tampilan sementara dan tidak dapat '
            'digunakan untuk pembayaran.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ganti dengan gambar QRIS asli HawaLaundry nanti.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _tampilanMetodePembayaran() {
    if (_metode == 'Transfer') {
      return _informasiTransfer();
    }

    if (_metode == 'QRIS') {
      return _informasiQRIS();
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tambah Pembayaran'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sisa tagihan: '
              '${widget.rupiah.format(widget.sisaTagihan)}',
              style: TextStyle(
                color: widget.pink,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _metode,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Metode Pembayaran',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Tunai',
                  child: Text('Tunai'),
                ),
                DropdownMenuItem(
                  value: 'Transfer',
                  child: Text('Transfer SeaBank'),
                ),
                DropdownMenuItem(
                  value: 'QRIS',
                  child: Text('QRIS'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    _metode = value;
                  });
                }
              },
            ),
            if (_metode != 'Tunai') ...[
              const SizedBox(height: 14),
              _tampilanMetodePembayaran(),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _jumlahController,
              keyboardType:
                  const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Jumlah Pembayaran',
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_pesanError != null) {
                  setState(() {
                    _pesanError = null;
                  });
                }
              },
            ),
            if (_pesanError != null) ...[
              const SizedBox(height: 8),
              Text(
                _pesanError!,
                style: const TextStyle(
                  color: Colors.red,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: widget.pink,
            foregroundColor: Colors.white,
          ),
          onPressed: _simpan,
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}