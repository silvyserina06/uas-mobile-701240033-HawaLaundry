
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/pelanggan.dart';

class PelangganProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Pelanggan> _daftarPelanggan = [];
  bool _isLoading = false;

  List<Pelanggan> get daftarPelanggan => _daftarPelanggan;
  bool get isLoading => _isLoading;

  // Mengambil semua data pelanggan
  Future<void> loadPelanggan() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      final hasil = await db.query(
        'pelanggan',
        orderBy: 'nama ASC',
      );

      _daftarPelanggan = hasil
          .map((data) => Pelanggan.fromMap(data))
          .toList();
    } catch (e) {
      debugPrint('Gagal mengambil data pelanggan: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Menambahkan pelanggan
  Future<void> tambahPelanggan(Pelanggan pelanggan) async {
    final db = await _dbHelper.database;

    await db.insert(
      'pelanggan',
      pelanggan.toMap(),
    );

    await loadPelanggan();
  }

  // Mengubah data pelanggan
  Future<void> ubahPelanggan(Pelanggan pelanggan) async {
    if (pelanggan.id == null) return;

    final db = await _dbHelper.database;

    await db.update(
      'pelanggan',
      pelanggan.toMap(),
      where: 'id = ?',
      whereArgs: [pelanggan.id],
    );

    await loadPelanggan();
  }

  // Menghapus pelanggan
  Future<void> hapusPelanggan(int id) async {
    final db = await _dbHelper.database;

    await db.delete(
      'pelanggan',
      where: 'id = ?',
      whereArgs: [id],
    );

    await loadPelanggan();
  }
}
