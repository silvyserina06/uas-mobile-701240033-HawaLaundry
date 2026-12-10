
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/pelanggan.dart';
import '../providers/pelanggan_providers.dart';

class PelangganScreen extends StatefulWidget {
  const PelangganScreen({super.key});

  @override
  State<PelangganScreen> createState() => _PelangganScreenState();
}

class _PelangganScreenState extends State<PelangganScreen> {
  final TextEditingController _searchController =
      TextEditingController();

  String _kataKunci = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Pelanggan> _filterPelanggan(
    List<Pelanggan> daftarPelanggan,
  ) {
    return daftarPelanggan.where((pelanggan) {
      return pelanggan.nama
              .toLowerCase()
              .contains(_kataKunci.toLowerCase()) ||
          pelanggan.noHp.contains(_kataKunci);
    }).toList();
  }

  // FORM TAMBAH DAN EDIT
  Future<void> _tampilkanForm({Pelanggan? pelanggan}) async {
    final provider = context.read<PelangganProvider>();

    final berhasil = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return FormPelangganDialog(
          pelanggan: pelanggan,
          provider: provider,
        );
      },
    );

    if (!mounted) return;

    if (berhasil == true) {
      try {
        await provider.loadPelanggan();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              pelanggan == null
                  ? 'Pelanggan berhasil ditambahkan'
                  : 'Data pelanggan berhasil diperbarui',
            ),
          ),
        );
      } catch (e) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memperbarui daftar: $e'),
          ),
        );
      }
    }
  }

  // KONFIRMASI HAPUS
  void _konfirmasiHapus(Pelanggan pelanggan) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.warning_amber_rounded,
            color: Colors.red,
            size: 40,
          ),
          title: const Text('Hapus Pelanggan?'),
          content: Text(
            'Apakah kamu yakin ingin menghapus ${pelanggan.nama}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                try {
                  final provider =
                      context.read<PelangganProvider>();

                  await provider.hapusPelanggan(pelanggan.id!);

                  if (!dialogContext.mounted) return;

                  Navigator.pop(dialogContext);

                  await provider.loadPelanggan();

                  if (!mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pelanggan berhasil dihapus'),
                    ),
                  );
                } catch (e) {
                  if (!dialogContext.mounted) return;

                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    SnackBar(
                      content: Text('Gagal menghapus pelanggan: $e'),
                    ),
                  );
                }
              },
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PelangganProvider>();

    final daftar = _filterPelanggan(
      provider.daftarPelanggan,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Data Pelanggan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          // PENCARIAN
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
                hintText: 'Cari nama atau nomor HP...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _kataKunci = '';
                          });
                        },
                        icon: const Icon(Icons.close),
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // JUDUL DAN TOMBOL TAMBAH
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Daftar Pelanggan (${provider.daftarPelanggan.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton.icon(
                  onPressed: () => _tampilkanForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE91E63),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // DAFTAR PELANGGAN
          Expanded(
            child: provider.isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : daftar.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline,
                              size: 65,
                              color: Colors.pink.shade200,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _kataKunci.isEmpty
                                  ? 'Belum ada pelanggan'
                                  : 'Pelanggan tidak ditemukan',
                              style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        itemCount: daftar.length,
                        itemBuilder: (context, index) {
                          final pelanggan = daftar[index];

                          return Card(
                            color: Colors.white,
                            margin: const EdgeInsets.only(bottom: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: ListTile(
                              contentPadding:
                                  const EdgeInsets.symmetric(
                                horizontal: 15,
                                vertical: 5,
                              ),
                              leading: CircleAvatar(
                                backgroundColor: Colors.pink.shade50,
                                child: const Icon(
                                  Icons.person,
                                  color: Color(0xFFE91E63),
                                ),
                              ),
                              title: Text(
                                pelanggan.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(pelanggan.noHp),
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _tampilkanForm(
                                      pelanggan: pelanggan,
                                    );
                                  } else if (value == 'hapus') {
                                    _konfirmasiHapus(pelanggan);
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit_outlined),
                                        SizedBox(width: 10),
                                        Text('Edit'),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'hapus',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline,
                                          color: Colors.red,
                                        ),
                                        SizedBox(width: 10),
                                        Text(
                                          'Hapus',
                                          style: TextStyle(
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

// WIDGET FORM PELANGGAN
class FormPelangganDialog extends StatefulWidget {
  final Pelanggan? pelanggan;
  final PelangganProvider provider;

  const FormPelangganDialog({
    super.key,
    this.pelanggan,
    required this.provider,
  });

  @override
  State<FormPelangganDialog> createState() =>
      _FormPelangganDialogState();
}

class _FormPelangganDialogState
    extends State<FormPelangganDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _namaController;
  late final TextEditingController _noHpController;

  bool _sedangMenyimpan = false;

  @override
  void initState() {
    super.initState();

    _namaController = TextEditingController(
      text: widget.pelanggan?.nama ?? '',
    );

    _noHpController = TextEditingController(
      text: widget.pelanggan?.noHp ?? '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    super.dispose();
  }

  Future<void> _simpanPelanggan() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _sedangMenyimpan = true;
    });

    try {
      final pelanggan = Pelanggan(
        id: widget.pelanggan?.id,
        nama: _namaController.text.trim(),
        noHp: _noHpController.text.trim(),
        createdAt: widget.pelanggan?.createdAt ??
            DateTime.now().toIso8601String(),
      );

      if (widget.pelanggan == null) {
        await widget.provider.tambahPelanggan(pelanggan);
      } else {
        await widget.provider.ubahPelanggan(pelanggan);
      }

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (e) {
      debugPrint('Gagal menyimpan pelanggan: $e');

      if (!mounted) return;

      setState(() {
        _sedangMenyimpan = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan data: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.pelanggan == null
            ? 'Tambah Pelanggan'
            : 'Edit Pelanggan',
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _namaController,
              enabled: !_sedangMenyimpan,
              decoration: const InputDecoration(
                labelText: 'Nama Pelanggan',
                prefixIcon: Icon(Icons.person_outline),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nama pelanggan wajib diisi';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _noHpController,
              enabled: !_sedangMenyimpan,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor HP',
                prefixIcon: Icon(Icons.phone_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Nomor HP wajib diisi';
                }

                if (!RegExp(r'^[0-9+]+$')
                    .hasMatch(value.trim())) {
                  return 'Nomor HP tidak valid';
                }

                if (value.trim().length < 8) {
                  return 'Nomor HP minimal 8 angka';
                }

                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sedangMenyimpan
              ? null
              : () {
                  Navigator.of(context).pop(false);
                },
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFE91E63),
            foregroundColor: Colors.white,
          ),
          onPressed:
              _sedangMenyimpan ? null : _simpanPelanggan,
          child: _sedangMenyimpan
              ? const SizedBox(
                  width: 20,
                  height: 20,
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
