
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/pengeluaran.dart';
import '../providers/pengeluaran_provider.dart';
import '../providers/pembayaran_provider.dart';

class KeuanganScreen extends StatefulWidget {
  const KeuanganScreen({super.key});

  @override
  State<KeuanganScreen> createState() => _KeuanganScreenState();
}

class _KeuanganScreenState extends State<KeuanganScreen> {
  String _filter = 'Hari Ini';
  DateTime _tanggalDipilih = DateTime.now();

  final DateFormat _formatTanggal = DateFormat('dd MMM yyyy', 'id_ID');

  String _rupiah(double nominal) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(nominal);
  }

  DateTime? _parseTanggal(String tanggal) {
    return DateTime.tryParse(tanggal);
  }

  String _tanggalTampil(String tanggal) {
    final parsed = _parseTanggal(tanggal);
    if (parsed == null) return tanggal;
    return _formatTanggal.format(parsed);
  }

  DateTime get _awalPeriode {
    switch (_filter) {
      case 'Mingguan':
        final awal = _tanggalDipilih.subtract(
          Duration(days: _tanggalDipilih.weekday - 1),
        );
        return DateTime(awal.year, awal.month, awal.day);

      case 'Bulanan':
        return DateTime(
          _tanggalDipilih.year,
          _tanggalDipilih.month,
          1,
        );

      default:
        return DateTime(
          _tanggalDipilih.year,
          _tanggalDipilih.month,
          _tanggalDipilih.day,
        );
    }
  }

  DateTime get _akhirPeriode {
    switch (_filter) {
      case 'Mingguan':
        return _awalPeriode.add(const Duration(days: 7));

      case 'Bulanan':
        return DateTime(
          _tanggalDipilih.year,
          _tanggalDipilih.month + 1,
          1,
        );

      default:
        return _awalPeriode.add(const Duration(days: 1));
    }
  }

  bool _dalamPeriode(String tanggal) {
    final parsed = _parseTanggal(tanggal);
    if (parsed == null) return false;

    return !parsed.isBefore(_awalPeriode) &&
        parsed.isBefore(_akhirPeriode);
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggalDipilih,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() {
        _tanggalDipilih = hasil;
        _filter = 'Tanggal';
      });
    }
  }

  Future<void> _tampilkanFormPengeluaran({
    Pengeluaran? pengeluaran,
  }) async {
    final berhasil = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return _FormPengeluaranDialog(
          pengeluaran: pengeluaran,
        );
      },
    );

    if (!mounted) return;

    if (berhasil == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            pengeluaran == null
                ? 'Pengeluaran berhasil ditambahkan.'
                : 'Pengeluaran berhasil diperbarui.',
          ),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  Future<void> _hapusPengeluaran(Pengeluaran pengeluaran) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Hapus Pengeluaran?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus '
            '"${pengeluaran.keterangan}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    if (konfirmasi == true && pengeluaran.id != null) {
      try {
        await context
            .read<PengeluaranProvider>()
            .hapusPengeluaran(pengeluaran.id!);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pengeluaran berhasil dihapus.'),
            backgroundColor: Colors.green,
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal menghapus pengeluaran: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _kartuRingkasan({
    required String judul,
    required String nominal,
    required IconData ikon,
    required Color warna,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.pink.withValues(alpha: 0.07),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: warna, size: 25),
            const SizedBox(height: 10),
            Text(
              judul,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                nominal,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: warna,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _judulBagian(String judul) {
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

  Widget _pesanKosong(String pesan) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 32,
            color: Colors.pink.shade200,
          ),
          const SizedBox(height: 8),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
        ],
      ),
    );
  }

  Widget _itemPengeluaran(Pengeluaran item) {
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.pink.shade50),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFFFEBEE),
          child: Icon(
            Icons.shopping_bag_outlined,
            color: Colors.redAccent,
          ),
        ),
        title: Text(
          item.keterangan,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(_tanggalTampil(item.tanggal)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '- ${_rupiah(item.nominal)}',
              style: const TextStyle(
                color: Colors.redAccent,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (pilihan) {
                if (pilihan == 'edit') {
                  _tampilkanFormPengeluaran(pengeluaran: item);
                } else if (pilihan == 'hapus') {
                  _hapusPengeluaran(item);
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined),
                      SizedBox(width: 8),
                      Text('Edit'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'hapus',
                  child: Row(
                    children: [
                      Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                      ),
                      SizedBox(width: 8),
                      Text('Hapus'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Keuangan',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _tampilkanFormPengeluaran(),
        backgroundColor: const Color(0xFFE91E63),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Pengeluaran'),
      ),
      body: Consumer2<PembayaranProvider, PengeluaranProvider>(
        builder: (
          context,
          pembayaranProvider,
          pengeluaranProvider,
          child,
        ) {
          final daftarPemasukan = pembayaranProvider.daftarPembayaran
              .where((item) => _dalamPeriode(item.tanggalBayar))
              .toList()
            ..sort(
              (a, b) => b.tanggalBayar.compareTo(a.tanggalBayar),
            );

          final daftarPengeluaran = pengeluaranProvider.daftarPengeluaran
              .where((item) => _dalamPeriode(item.tanggal))
              .toList()
            ..sort(
              (a, b) => b.tanggal.compareTo(a.tanggal),
            );

          final totalPemasukan = daftarPemasukan.fold<double>(
            0,
            (total, item) => total + item.jumlahBayar,
          );

          final totalPengeluaran = daftarPengeluaran.fold<double>(
            0,
            (total, item) => total + item.nominal,
          );

          final saldoBersih = totalPemasukan - totalPengeluaran;

          return RefreshIndicator(
            color: const Color(0xFFE91E63),
            onRefresh: () async {
              await pembayaranProvider.loadPembayaran();
              await pengeluaranProvider.loadPengeluaran();
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                _judulBagian('Periode Keuangan'),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final pilihan in [
                      'Hari Ini',
                      'Mingguan',
                      'Bulanan',
                      'Tanggal',
                    ])
                      ChoiceChip(
                        label: Text(pilihan),
                        selected: _filter == pilihan,
                        selectedColor: const Color(0xFFFFC1D6),
                        onSelected: (_) {
                          if (pilihan == 'Tanggal') {
                            _pilihTanggal();
                          } else {
                            setState(() {
                              _filter = pilihan;
                              _tanggalDipilih = DateTime.now();
                            });
                          }
                        },
                      ),
                  ],
                ),

                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE4ED),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month,
                        color: Color(0xFFE91E63),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _filter == 'Bulanan'
                              ? DateFormat('MMMM yyyy', 'id_ID')
                                  .format(_tanggalDipilih)
                              : _filter == 'Mingguan'
                                  ? '${_formatTanggal.format(_awalPeriode)} - '
                                      '${_formatTanggal.format(
                                      _akhirPeriode.subtract(
                                        const Duration(days: 1),
                                      ),
                                    )}'
                                  : _formatTanggal.format(_tanggalDipilih),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (_filter == 'Tanggal')
                        const Icon(
                          Icons.edit_calendar,
                          color: Color(0xFFE91E63),
                        ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                _judulBagian('Ringkasan Keuangan'),

                Row(
                  children: [
                    _kartuRingkasan(
                      judul: 'Pemasukan',
                      nominal: _rupiah(totalPemasukan),
                      ikon: Icons.trending_up,
                      warna: Colors.green,
                    ),
                    const SizedBox(width: 10),
                    _kartuRingkasan(
                      judul: 'Pengeluaran',
                      nominal: _rupiah(totalPengeluaran),
                      ikon: Icons.trending_down,
                      warna: Colors.redAccent,
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFFE91E63),
                        Color(0xFFFF80AB),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.account_balance_wallet,
                            color: Colors.white,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Saldo Bersih',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _rupiah(saldoBersih),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),
                _judulBagian('Riwayat Pemasukan'),

                if (daftarPemasukan.isEmpty)
                  _pesanKosong(
                    'Belum ada pemasukan pada periode ini.',
                  )
                else
                  ...daftarPemasukan.map(
                    (item) => Card(
                      color: Colors.white,
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(color: Colors.pink.shade50),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Color(0xFFE8F5E9),
                          child: Icon(
                            Icons.arrow_downward,
                            color: Colors.green,
                          ),
                        ),
                        title: Text(
                          'Pesanan #${item.pesananId}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          '${_tanggalTampil(item.tanggalBayar)} • ${item.metode}',
                        ),
                        trailing: Text(
                          '+ ${_rupiah(item.jumlahBayar)}',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 20),
                _judulBagian('Riwayat Pengeluaran'),

                if (daftarPengeluaran.isEmpty)
                  _pesanKosong(
                    'Belum ada pengeluaran pada periode ini.',
                  )
                else
                  ...daftarPengeluaran.map(_itemPengeluaran),
              ],
            ),
          );
        },
      ),
    );
  }
}

// FORM TAMBAH DAN EDIT PENGELUARAN

class _FormPengeluaranDialog extends StatefulWidget {
  final Pengeluaran? pengeluaran;

  const _FormPengeluaranDialog({
    this.pengeluaran,
  });

  @override
  State<_FormPengeluaranDialog> createState() =>
      _FormPengeluaranDialogState();
}

class _FormPengeluaranDialogState
    extends State<_FormPengeluaranDialog> {
  late final TextEditingController _keteranganController;
  late final TextEditingController _nominalController;

  late DateTime _tanggal;

  bool _menyimpan = false;

  final DateFormat _formatTanggal =
      DateFormat('dd MMM yyyy', 'id_ID');

  final DateFormat _formatDatabase =
      DateFormat('yyyy-MM-dd');

  @override
  void initState() {
    super.initState();

    _keteranganController = TextEditingController(
      text: widget.pengeluaran?.keterangan ?? '',
    );

    _nominalController = TextEditingController(
      text: widget.pengeluaran == null
          ? ''
          : widget.pengeluaran!.nominal.toStringAsFixed(0),
    );

    _tanggal = DateTime.tryParse(
          widget.pengeluaran?.tanggal ?? '',
        ) ??
        DateTime.now();
  }

  @override
  void dispose() {
    _keteranganController.dispose();
    _nominalController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (!mounted) return;

    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
      });
    }
  }

  Future<void> _simpan() async {
    final keterangan = _keteranganController.text.trim();

    final nominal = double.tryParse(
      _nominalController.text.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      ),
    );

    if (keterangan.isEmpty ||
        nominal == null ||
        nominal <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Lengkapi keterangan dan nominal dengan benar.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _menyimpan = true;
    });

    try {
      final data = Pengeluaran(
        id: widget.pengeluaran?.id,
        tanggal: _formatDatabase.format(_tanggal),
        keterangan: keterangan,
        nominal: nominal,
      );

      final provider = context.read<PengeluaranProvider>();

      if (widget.pengeluaran == null) {
        await provider.tambahPengeluaran(data);
      } else {
        await provider.ubahPengeluaran(data);
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _menyimpan = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pengeluaran: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.pengeluaran == null
            ? 'Tambah Pengeluaran'
            : 'Edit Pengeluaran',
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _keteranganController,
              enabled: !_menyimpan,
              decoration: const InputDecoration(
                labelText: 'Keterangan',
                hintText: 'Contoh: Pembelian deterjen',
                prefixIcon: Icon(Icons.description_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nominalController,
              enabled: !_menyimpan,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal',
                hintText: 'Contoh: 50000',
                prefixIcon: Icon(Icons.payments_outlined),
                prefixText: 'Rp ',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _menyimpan ? null : _pilihTanggal,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal Pengeluaran',
                  prefixIcon: Icon(Icons.calendar_month),
                  border: OutlineInputBorder(),
                ),
                child: Text(
                  _formatTanggal.format(_tanggal),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _menyimpan
              ? null
              : () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: _menyimpan ? null : _simpan,
          child: _menyimpan
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Simpan'),
        ),
      ],
    );
  }
}
