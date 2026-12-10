
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/pembayaran.dart';

class PembayaranProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Pembayaran> _daftarPembayaran = [];
  bool _isLoading = false;

  List<Pembayaran> get daftarPembayaran => _daftarPembayaran;
  bool get isLoading => _isLoading;

  // Mengambil semua pembayaran
  Future<void> loadPembayaran() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      final hasil = await db.query(
        'pembayaran',
        orderBy: 'tanggal_bayar DESC',
      );

      _daftarPembayaran = hasil
          .map((data) => Pembayaran.fromMap(data))
          .toList();
    } catch (e) {
      debugPrint('Gagal mengambil pembayaran: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Mengambil pembayaran berdasarkan pesanan
  Future<List<Pembayaran>> loadPembayaranByPesanan(
    int pesananId,
  ) async {
    final db = await _dbHelper.database;

    final hasil = await db.query(
      'pembayaran',
      where: 'pesanan_id = ?',
      whereArgs: [pesananId],
      orderBy: 'tanggal_bayar ASC',
    );

    return hasil
        .map((data) => Pembayaran.fromMap(data))
        .toList();
  }

  // Menghitung total pembayaran suatu pesanan
  Future<double> hitungTotalPembayaran(int pesananId) async {
    final db = await _dbHelper.database;

    final hasil = await db.rawQuery(
      '''
      SELECT SUM(jumlah_bayar) AS total
      FROM pembayaran
      WHERE pesanan_id = ?
      ''',
      [pesananId],
    );

    return (hasil.first['total'] as num?)?.toDouble() ?? 0;
  }

  // Menambahkan pembayaran
  Future<void> tambahPembayaran(Pembayaran pembayaran) async {
    final db = await _dbHelper.database;

    await db.insert(
      'pembayaran',
      pembayaran.toMap()..remove('id'),
    );

    await loadPembayaran();
  }

  // Menghapus pembayaran
  Future<void> hapusPembayaran(int id) async {
    final db = await _dbHelper.database;

    await db.delete(
      'pembayaran',
      where: 'id = ?',
      whereArgs: [id],
    );

    await loadPembayaran();
  }

  // Menentukan status pembayaran
  Future<String> statusPembayaran(
    int pesananId,
    double totalPesanan,
  ) async {
    final totalDibayar = await hitungTotalPembayaran(pesananId);

    if (totalDibayar <= 0) {
      return 'Belum Dibayar';
    } else if (totalDibayar < totalPesanan) {
      return 'Belum Lunas';
    } else {
      return 'Lunas';
    }
  }
}
