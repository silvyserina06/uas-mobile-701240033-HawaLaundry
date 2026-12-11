
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/pesanan.dart';
import '../models/detail_pesanan.dart';
import '../providers/pesanan_provider.dart';
import '../providers/pelanggan_providers.dart';
import 'detail_pesanan_screen.dart';

class PesananScreen extends StatefulWidget {
  const PesananScreen({super.key});

  @override
  State<PesananScreen> createState() => _PesananScreenState();
}

class _PesananScreenState extends State<PesananScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _kataKunci = '';
  String _filterStatus = 'Semua';

  final Color pink = const Color(0xFFE91E63);

  final NumberFormat rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _bukaFormTambah() async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => const FormTambahPesananScreen(),
      ),
    );

    if (berhasil == true && mounted) {
      await context.read<PesananProvider>().loadPesanan();
    }
  }

  Future<void> _bukaDetail(
    Pesanan pesanan,
    String nama,
    String noHp,
  ) async {
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPesananScreen(
          pesanan: pesanan,
          namaPelanggan: nama,
          noHp: noHp,
        ),
      ),
    );

    if (berhasil == true && mounted) {
      await context.read<PesananProvider>().loadPesanan();
    }
  }

  String _formatTanggal(String tanggal) {
    try {
      return DateFormat('dd MMM yyyy', 'id_ID')
          .format(DateTime.parse(tanggal));
    } catch (_) {
      return tanggal;
    }
  }

  Color _warnaStatus(String status) {
    switch (status.toLowerCase()) {
      case 'selesai':
        return Colors.green;
      case 'sedang diproses':
        return Colors.orange;
      case 'diambil':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final pesananProvider = context.watch<PesananProvider>();
    final pelangganProvider = context.watch<PelangganProvider>();

    final semuaPesanan = pesananProvider.daftarPesanan;
    final daftarPelanggan = pelangganProvider.daftarPelanggan;

    final daftarFilter = semuaPesanan.where((pesanan) {
      final pelangganCocok = daftarPelanggan.where(
        (p) => p.id == pesanan.pelangganId,
      );

      final nama = pelangganCocok.isEmpty
          ? ''
          : pelangganCocok.first.nama;

      final cocokKataKunci =
          pesanan.kodePesanan.toLowerCase().contains(
                _kataKunci.toLowerCase(),
              ) ||
              nama.toLowerCase().contains(
                _kataKunci.toLowerCase(),
              );

      final cocokStatus = _filterStatus == 'Semua' ||
          pesanan.statusPesanan.toLowerCase() ==
              _filterStatus.toLowerCase();

      return cocokKataKunci && cocokStatus;
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Data Pesanan',
          style: TextStyle(
            color: pink,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _kataKunci = value;
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari kode atau nama pelanggan...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          SizedBox(
            height: 45,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _filterChip('Semua'),
                _filterChip('Sedang Diproses'),
                _filterChip('Selesai'),
                _filterChip('Diambil'),
              ],
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: pesananProvider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : daftarFilter.isEmpty
                    ? _tampilanKosong()
                    : RefreshIndicator(
                        onRefresh: () =>
                            pesananProvider.loadPesanan(),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(
                            16, 4, 16, 90,
                          ),
                          itemCount: daftarFilter.length,
                          itemBuilder: (context, index) {
                            final pesanan = daftarFilter[index];

                            final pelangganCocok =
                                daftarPelanggan.where(
                              (p) => p.id == pesanan.pelangganId,
                            );

                            final nama = pelangganCocok.isEmpty
                                ? 'Pelanggan tidak ditemukan'
                                : pelangganCocok.first.nama;

                            final noHp = pelangganCocok.isEmpty
                                ? '-'
                                : pelangganCocok.first.noHp;

                            return _kartuPesanan(
                              pesanan,
                              nama,
                              noHp,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _bukaFormTambah,
        backgroundColor: pink,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Pesanan'),
      ),
    );
  }

  Widget _filterChip(String status) {
    final terpilih = _filterStatus == status;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(status),
        selected: terpilih,
        selectedColor: pink,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: terpilih ? Colors.white : Colors.black87,
        ),
        onSelected: (_) {
          setState(() {
            _filterStatus = status;
          });
        },
      ),
    );
  }

  Widget _kartuPesanan(
    Pesanan pesanan,
    String nama,
    String noHp,
  ) {
    final warna = _warnaStatus(pesanan.statusPesanan);

    return Card(
      color: Colors.white,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _bukaDetail(pesanan, nama, noHp),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      pesanan.kodePesanan,
                      style: TextStyle(
                        color: pink,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: warna.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      pesanan.statusPesanan,
                      style: TextStyle(
                        color: warna,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.person_outline, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(nama)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.phone_outlined, size: 18),
                  const SizedBox(width: 8),
                  Expanded(child: Text(noHp)),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Masuk: ${_formatTanggal(pesanan.tanggalMasuk)}',
                style: const TextStyle(color: Colors.black54),
              ),
              if (pesanan.estimasiSelesai != null)
                Text(
                  'Estimasi selesai: ${_formatTanggal(pesanan.estimasiSelesai!)}',
                  style: const TextStyle(color: Colors.black54),
                ),
              const Divider(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Biaya'),
                  Text(
                    rupiah.format(pesanan.totalBiaya),
                    style: TextStyle(
                      color: pink,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Lihat Detail →',
                  style: TextStyle(
                    color: pink,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tampilanKosong() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 70,
            color: pink.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          const Text(
            'Belum Ada Pesanan',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Data pesanan yang dibuat akan muncul di sini.',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// FORM TAMBAH PESANAN
// ======================================================

class FormTambahPesananScreen extends StatefulWidget {
  const FormTambahPesananScreen({super.key});

  @override
  State<FormTambahPesananScreen> createState() =>
      _FormTambahPesananScreenState();
}

class _FormTambahPesananScreenState
    extends State<FormTambahPesananScreen> {
  final _formKey = GlobalKey<FormState>();

  final Color pink = const Color(0xFFE91E63);

  int? _pelangganId;

  DateTime _tanggalMasuk = DateTime.now();

  DateTime _estimasiSelesai =
      DateTime.now().add(const Duration(days: 3));

  final TextEditingController _catatanController =
      TextEditingController();

  final List<_ItemLaundry> _daftarItem = [
    _ItemLaundry(),
  ];

  bool _isSaving = false;

  @override
  void dispose() {
    _catatanController.dispose();

    for (final item in _daftarItem) {
      item.dispose();
    }

    super.dispose();
  }

  double get _totalBiaya {
    return _daftarItem.fold(
      0,
      (total, item) => total + item.subtotal,
    );
  }

  String _tanggalDatabase(DateTime tanggal) {
    return DateFormat('yyyy-MM-dd').format(tanggal);
  }

  String _tanggalTampilan(DateTime tanggal) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(tanggal);
  }

  Future<void> _pilihTanggal(bool tanggalMasuk) async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: tanggalMasuk
          ? _tanggalMasuk
          : _estimasiSelesai,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: pink,
            ),
          ),
          child: child!,
        );
      },
    );

    if (hasil != null && mounted) {
      setState(() {
        if (tanggalMasuk) {
          _tanggalMasuk = hasil;

          if (_estimasiSelesai.isBefore(hasil)) {
            _estimasiSelesai =
                hasil.add(const Duration(days: 3));
          }
        } else {
          _estimasiSelesai = hasil;
        }
      });
    }
  }

  void _tambahItem() {
    setState(() {
      _daftarItem.add(_ItemLaundry());
    });
  }

  void _hapusItem(int index) {
    if (_daftarItem.length <= 1) return;

    setState(() {
      _daftarItem[index].dispose();
      _daftarItem.removeAt(index);
    });
  }

  Future<void> _simpanPesanan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_pelangganId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Silakan pilih pelanggan terlebih dahulu.'),
        ),
      );
      return;
    }

    if (_estimasiSelesai.isBefore(_tanggalMasuk)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Estimasi selesai tidak boleh sebelum tanggal masuk.',
          ),
        ),
      );
      return;
    }

    if (_daftarItem.any((item) => item.subtotal <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Pastikan berat atau jumlah barang sudah diisi.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final provider = context.read<PesananProvider>();

      final kodePesanan =
          'PSN${DateTime.now().millisecondsSinceEpoch}';

      final pesanan = Pesanan(
        pelangganId: _pelangganId!,
        kodePesanan: kodePesanan,
        tanggalMasuk: _tanggalDatabase(_tanggalMasuk),
        estimasiSelesai:
            _tanggalDatabase(_estimasiSelesai),
        statusPesanan: 'Sedang Diproses',
        catatan: _catatanController.text.trim().isEmpty
            ? null
            : _catatanController.text.trim(),
        totalBiaya: _totalBiaya,
      );

      final detailPesanan = _daftarItem.map((item) {
        return DetailPesanan(
          pesananId: 0,
          kategori: item.kategori,
          jenisBarang: item.kategori == 'Kiloan'
              ? 'Pakaian'
              : item.jenisBarang,
          ukuran: item.kategori == 'Satuan' &&
                  item.jenisBarang == 'Boneka'
              ? item.ukuran
              : null,
          jenisLayanan: item.kategori == 'Kiloan'
              ? item.jenisLayanan
              : null,
          jenisPengerjaan: item.kategori == 'Kiloan'
              ? item.jenisPengerjaan
              : null,
          beratKg: item.kategori == 'Kiloan'
              ? item.berat
              : 0,
          jumlah: item.kategori == 'Satuan'
              ? item.jumlah
              : 1,
          hargaSatuan: item.hargaSatuan,
          subtotal: item.subtotal,
        );
      }).toList();

      await provider.tambahPesanan(
        pesanan,
        detailPesanan,
      );

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan pesanan: $e'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final daftarPelanggan =
        context.watch<PelangganProvider>().daftarPelanggan;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF5F8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: pink,
        title: const Text(
          'Tambah Pesanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _judulBagian('Informasi Pelanggan'),
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: DropdownButtonFormField<int>(
                  initialValue: _pelangganId,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Pilih Pelanggan',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  items: daftarPelanggan.map((pelanggan) {
                    return DropdownMenuItem<int>(
                      value: pelanggan.id,
                      child: Text(
                        '${pelanggan.nama} - ${pelanggan.noHp}',
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _pelangganId = value;
                    });
                  },
                ),
              ),
            ),

            const SizedBox(height: 20),

            _judulBagian('Detail Laundry'),

            ...List.generate(_daftarItem.length, (index) {
              return _kartuItem(index);
            }),

            OutlinedButton.icon(
              onPressed: _tambahItem,
              icon: const Icon(Icons.add),
              label: const Text('Tambah Jenis Laundry'),
              style: OutlinedButton.styleFrom(
                foregroundColor: pink,
                side: BorderSide(color: pink),
                padding: const EdgeInsets.all(14),
              ),
            ),

            const SizedBox(height: 20),

            _judulBagian('Tanggal Pesanan'),

            Card(
              color: Colors.white,
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(
                      Icons.calendar_today,
                      color: pink,
                    ),
                    title: const Text('Tanggal Masuk'),
                    subtitle: Text(
                      _tanggalTampilan(_tanggalMasuk),
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () => _pilihTanggal(true),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: Icon(
                      Icons.event_available,
                      color: pink,
                    ),
                    title: const Text('Estimasi Selesai'),
                    subtitle: Text(
                      _tanggalTampilan(_estimasiSelesai),
                    ),
                    trailing: const Icon(Icons.edit_calendar),
                    onTap: () => _pilihTanggal(false),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            _judulBagian('Catatan Tambahan'),

            TextFormField(
              controller: _catatanController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Masukkan catatan jika ada...',
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'TOTAL PESANAN',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      NumberFormat.currency(
                        locale: 'id_ID',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(_totalBiaya),
                      style: TextStyle(
                        color: pink,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isSaving ? null : _simpanPesanan,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving ? 'Menyimpan...' : 'Simpan Pesanan',
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: pink,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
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

  Widget _kartuItem(int index) {
    final item = _daftarItem[index];

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Laundry ${index + 1}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                if (_daftarItem.length > 1)
                  IconButton(
                    onPressed: () => _hapusItem(index),
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                  ),
              ],
            ),

            DropdownButtonFormField<String>(
              initialValue: item.kategori,
              decoration: const InputDecoration(
                labelText: 'Kategori Laundry',
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Kiloan',
                  child: Text('Kiloan'),
                ),
                DropdownMenuItem(
                  value: 'Satuan',
                  child: Text('Satuan'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  item.kategori = value;
                  item.jenisBarang = 'Boneka';
                  item.ukuran = 'Besar';
                  item.jenisLayanan = 'Cuci Setrika';
                  item.jenisPengerjaan = 'Reguler';
                });
              },
            ),

            const SizedBox(height: 12),

            if (item.kategori == 'Kiloan') ...[
              DropdownButtonFormField<String>(
                initialValue: item.jenisLayanan,
                decoration: const InputDecoration(
                  labelText: 'Jenis Layanan',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Cuci Setrika',
                    child: Text('Cuci Setrika'),
                  ),
                  DropdownMenuItem(
                    value: 'Cuci Kering',
                    child: Text('Cuci Kering'),
                  ),
                  DropdownMenuItem(
                    value: 'Setrika Saja',
                    child: Text('Setrika Saja'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    item.jenisLayanan = value;
                  });
                },
              ),

              DropdownButtonFormField<String>(
                initialValue: item.jenisPengerjaan,
                decoration: const InputDecoration(
                  labelText: 'Jenis Pengerjaan',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Reguler',
                    child: Text('Reguler (±3 hari)'),
                  ),
                  DropdownMenuItem(
                    value: 'Express',
                    child: Text('Express (±1 hari)'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    item.jenisPengerjaan = value;
                  });
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: item.beratController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Berat (kg)',
                  suffixText: 'kg',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  if (item.kategori == 'Kiloan' &&
                      (double.tryParse(
                            (value ?? '').replaceAll(',', '.'),
                          ) ??
                          0) <=
                          0) {
                    return 'Masukkan berat lebih dari 0';
                  }
                  return null;
                },
              ),
            ] else ...[
              DropdownButtonFormField<String>(
                initialValue: item.jenisBarang,
                decoration: const InputDecoration(
                  labelText: 'Jenis Barang',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Boneka',
                    child: Text('Boneka'),
                  ),
                  DropdownMenuItem(
                    value: 'Hordeng',
                    child: Text('Hordeng'),
                  ),
                  DropdownMenuItem(
                    value: 'Selimut',
                    child: Text('Selimut'),
                  ),
                  DropdownMenuItem(
                    value: 'Bed Cover',
                    child: Text('Bed Cover'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;
                  setState(() {
                    item.jenisBarang = value;
                  });
                },
              ),

              if (item.jenisBarang == 'Boneka')
                DropdownButtonFormField<String>(
                  initialValue: item.ukuran,
                  decoration: const InputDecoration(
                    labelText: 'Ukuran Boneka',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'Besar',
                      child: Text('Besar'),
                    ),
                    DropdownMenuItem(
                      value: 'Sedang',
                      child: Text('Sedang'),
                    ),
                    DropdownMenuItem(
                      value: 'Kecil',
                      child: Text('Kecil'),
                    ),
                  ],
                  onChanged: (value) {
                    if (value == null) return;
                    setState(() {
                      item.ukuran = value;
                    });
                  },
                ),

              const SizedBox(height: 12),

              TextFormField(
                controller: item.jumlahController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah Barang',
                  suffixText: 'buah',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
                validator: (value) {
                  if (item.kategori == 'Satuan' &&
                      (int.tryParse(value ?? '') ?? 0) <= 0) {
                    return 'Masukkan jumlah lebih dari 0';
                  }
                  return null;
                },
              ),
            ],

            const SizedBox(height: 12),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Harga: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(item.hargaSatuan)}${item.kategori == 'Kiloan' ? '/kg' : '/buah'}',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Subtotal: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(item.subtotal)}',
                    style: TextStyle(
                      color: pink,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================================================
// DATA SEMENTARA ITEM LAUNDRY PADA FORM
// ======================================================

class _ItemLaundry {
  String kategori = 'Kiloan';

  String jenisBarang = 'Boneka';
  String ukuran = 'Besar';

  String jenisLayanan = 'Cuci Setrika';
  String jenisPengerjaan = 'Reguler';

  final TextEditingController beratController =
      TextEditingController();

  final TextEditingController jumlahController =
      TextEditingController(text: '1');

  double get berat {
    return double.tryParse(
          beratController.text.replaceAll(',', '.'),
        ) ??
        0;
  }

  int get jumlah {
    return int.tryParse(jumlahController.text) ?? 0;
  }

  double get hargaSatuan {
    if (kategori == 'Kiloan') {
      if (jenisPengerjaan == 'Express') {
        return 8000;
      }

      switch (jenisLayanan) {
        case 'Cuci Setrika':
          return 7000;
        case 'Cuci Kering':
          return 5000;
        case 'Setrika Saja':
          return 4000;
        default:
          return 0;
      }
    }

    if (jenisBarang == 'Boneka') {
      switch (ukuran) {
        case 'Besar':
          return 30000;
        case 'Sedang':
          return 20000;
        case 'Kecil':
          return 10000;
      }
    }

    switch (jenisBarang) {
      case 'Hordeng':
      case 'Selimut':
        return 10000;
      case 'Bed Cover':
        return 35000;
      default:
        return 0;
    }
  }

  double get subtotal {
    if (kategori == 'Kiloan') {
      return berat * hargaSatuan;
    }

    return jumlah * hargaSatuan;
  }

  void dispose() {
    beratController.dispose();
    jumlahController.dispose();
  }
}
