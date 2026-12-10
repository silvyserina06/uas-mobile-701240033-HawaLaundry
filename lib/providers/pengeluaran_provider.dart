
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/pengeluaran.dart';

class PengeluaranProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Pengeluaran> _daftarPengeluaran = [];
  bool _isLoading = false;

  List<Pengeluaran> get daftarPengeluaran => _daftarPengeluaran;
  bool get isLoading => _isLoading;

  // Mengambil semua pengeluaran
  Future<void> loadPengeluaran() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      final hasil = await db.query(
        'pengeluaran',
        orderBy: 'tanggal DESC',
      );

      _daftarPengeluaran = hasil
          .map((data) => Pengeluaran.fromMap(data))
          .toList();
    } catch (e) {
      debugPrint('Gagal mengambil pengeluaran: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Menambahkan pengeluaran
  Future<void> tambahPengeluaran(Pengeluaran pengeluaran) async {
    final db = await _dbHelper.database;

    await db.insert(
      'pengeluaran',
      pengeluaran.toMap()..remove('id'),
    );

    await loadPengeluaran();
  }

  // Mengubah pengeluaran
  Future<void> ubahPengeluaran(Pengeluaran pengeluaran) async {
    if (pengeluaran.id == null) return;

    final db = await _dbHelper.database;

    await db.update(
      'pengeluaran',
      pengeluaran.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [pengeluaran.id],
    );

    await loadPengeluaran();
  }

  // Menghapus pengeluaran
  Future<void> hapusPengeluaran(int id) async {
    final db = await _dbHelper.database;

    await db.delete(
      'pengeluaran',
      where: 'id = ?',
      whereArgs: [id],
    );

    await loadPengeluaran();
  }

  // Menghitung total pengeluaran
  Future<double> hitungTotalPengeluaran() async {
    final db = await _dbHelper.database;

    final hasil = await db.rawQuery(
      'SELECT SUM(nominal) AS total FROM pengeluaran',
    );

    return (hasil.first['total'] as num?)?.toDouble() ?? 0;
  }
}
