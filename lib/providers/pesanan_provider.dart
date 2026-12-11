
import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/pesanan.dart';
import '../models/detail_pesanan.dart';

class PesananProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<Pesanan> _daftarPesanan = [];
  bool _isLoading = false;

  List<Pesanan> get daftarPesanan => _daftarPesanan;
  bool get isLoading => _isLoading;

  // Mengambil semua pesanan.
  // ID terbesar ditampilkan paling atas (pesanan terbaru).
  Future<void> loadPesanan() async {
    _isLoading = true;
    notifyListeners();

    try {
      final db = await _dbHelper.database;

      final hasil = await db.query(
        'pesanan',
        orderBy: 'id DESC',
      );

      _daftarPesanan = hasil
          .map((data) => Pesanan.fromMap(data))
          .toList();
    } catch (e) {
      debugPrint('Gagal mengambil pesanan: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mengambil detail dari satu pesanan.
  Future<List<DetailPesanan>> loadDetailPesanan(
    int pesananId,
  ) async {
    final db = await _dbHelper.database;

    final hasil = await db.query(
      'detail_pesanan',
      where: 'pesanan_id = ?',
      whereArgs: [pesananId],
    );

    return hasil
        .map((data) => DetailPesanan.fromMap(data))
        .toList();
  }

  // Menambahkan pesanan beserta detailnya.
  Future<void> tambahPesanan(
    Pesanan pesanan,
    List<DetailPesanan> daftarDetail,
  ) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final pesananId = await txn.insert(
        'pesanan',
        pesanan.toMap()..remove('id'),
      );

      for (final detail in daftarDetail) {
        final dataDetail = detail.toMap()
          ..remove('id')
          ..['pesanan_id'] = pesananId;

        await txn.insert(
          'detail_pesanan',
          dataDetail,
        );
      }
    });

    await loadPesanan();
  }

  // Mengubah pesanan beserta detailnya.
  Future<void> ubahPesanan(
    Pesanan pesanan,
    List<DetailPesanan> daftarDetail,
  ) async {
    if (pesanan.id == null) return;

    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.update(
        'pesanan',
        pesanan.toMap()..remove('id'),
        where: 'id = ?',
        whereArgs: [pesanan.id],
      );

      await txn.delete(
        'detail_pesanan',
        where: 'pesanan_id = ?',
        whereArgs: [pesanan.id],
      );

      for (final detail in daftarDetail) {
        final dataDetail = detail.toMap()
          ..remove('id')
          ..['pesanan_id'] = pesanan.id;

        await txn.insert(
          'detail_pesanan',
          dataDetail,
        );
      }
    });

    await loadPesanan();
  }

  // Menghapus pesanan.
  Future<void> hapusPesanan(int id) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      await txn.delete(
        'detail_pesanan',
        where: 'pesanan_id = ?',
        whereArgs: [id],
      );

      await txn.delete(
        'pesanan',
        where: 'id = ?',
        whereArgs: [id],
      );
    });

    await loadPesanan();
  }

  // Mengubah status pesanan.
  Future<void> ubahStatusPesanan(
    int id,
    String status,
  ) async {
    final db = await _dbHelper.database;

    await db.update(
      'pesanan',
      {'status_pesanan': status},
      where: 'id = ?',
      whereArgs: [id],
    );

    await loadPesanan();
  }
}
