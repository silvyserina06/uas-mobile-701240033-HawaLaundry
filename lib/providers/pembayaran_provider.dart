
import 'package:flutter/foundation.dart';
import '../database/database_helper.dart';
import '../models/pembayaran.dart';

class PembayaranProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Pembayaran> _daftarPembayaran = [];

  List<Pembayaran> get daftarPembayaran => _daftarPembayaran;

  Future<void> loadPembayaran() async {
    final db = await _dbHelper.database;

    final hasil = await db.query(
      'pembayaran',
      orderBy: 'tanggal_bayar DESC',
    );

    _daftarPembayaran = hasil
        .map((data) => Pembayaran.fromMap(data))
        .toList();

    notifyListeners();
  }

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

    return hasil.map((data) => Pembayaran.fromMap(data)).toList();
  }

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

  Future<void> tambahPembayaran(Pembayaran pembayaran) async {
    final db = await _dbHelper.database;

    await db.insert(
      'pembayaran',
      pembayaran.toMap()..remove('id'),
    );
  }

  Future<void> hapusPembayaran(int id) async {
    final db = await _dbHelper.database;

    await db.delete(
      'pembayaran',
      where: 'id = ?',
      whereArgs: [id],
    );

    await loadPembayaran();
  }

  Future<String> statusPembayaran(
    int pesananId,
    double totalPesanan,
  ) async {
    final totalDibayar = await hitungTotalPembayaran(pesananId);

    if (totalDibayar <= 0) return 'Belum Dibayar';
    if (totalDibayar < totalPesanan) return 'Belum Lunas';

    return 'Lunas';
  }
}
