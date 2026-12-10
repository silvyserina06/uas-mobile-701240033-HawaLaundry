
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }

    _database = await _initDB('hawalaundry.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,

      // Aktifkan foreign key setiap koneksi dibuka.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pelanggan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        no_hp TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pelanggan_id INTEGER NOT NULL,
        kode_pesanan TEXT NOT NULL UNIQUE,
        tanggal_masuk TEXT NOT NULL,
        estimasi_selesai TEXT,
        status_pesanan TEXT NOT NULL,
        catatan TEXT,
        total_biaya REAL NOT NULL DEFAULT 0,
        FOREIGN KEY (pelanggan_id)
          REFERENCES pelanggan (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE detail_pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pesanan_id INTEGER NOT NULL,
        kategori TEXT NOT NULL,
        jenis_barang TEXT NOT NULL,
        ukuran TEXT,
        jenis_layanan TEXT,
        jenis_pengerjaan TEXT,
        berat_kg REAL NOT NULL DEFAULT 0,
        jumlah INTEGER NOT NULL DEFAULT 1,
        harga_satuan REAL NOT NULL,
        subtotal REAL NOT NULL,
        FOREIGN KEY (pesanan_id)
          REFERENCES pesanan (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE pembayaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pesanan_id INTEGER NOT NULL,
        tanggal_bayar TEXT NOT NULL,
        jumlah_bayar REAL NOT NULL,
        metode TEXT NOT NULL,
        FOREIGN KEY (pesanan_id)
          REFERENCES pesanan (id)
          ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE pengeluaran (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        tanggal TEXT NOT NULL,
        keterangan TEXT NOT NULL,
        nominal REAL NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
    }

    _database = null;
  }
}
