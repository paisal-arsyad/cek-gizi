import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:intl/intl.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    String path = join(await getDatabasesPath(), "gizi.db");
    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute("PRAGMA foreign_keys = ON"); // aktifkan FK
      },
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE individu (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nik TEXT UNIQUE,
          nama TEXT,
          jenis_kelamin TEXT,
          tanggal_lahir TEXT,
          alamat TEXT,
          no_hp TEXT,
          kelas TEXT,
          keterangan TEXT
        )
      ''');

        await db.execute('''
        CREATE TABLE gizi (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nik TEXT,
          tanggal_ukur TEXT,
          tbadan REAL,
          bbadan REAL,
          FOREIGN KEY (nik) REFERENCES individu (nik) ON DELETE CASCADE ON UPDATE CASCADE
        )
      ''');

        // ✅ Tambahkan index biar query cepat
        await db.execute('CREATE INDEX idx_gizi_nik ON gizi (nik)');
      },
    );
  }

  Future<bool> checkNikExists(String nik) async {
    final dbClient = await db;
    final result = await dbClient.query(
      'individu',
      where: 'nik = ?',
      whereArgs: [nik],
    );
    return result.isNotEmpty;
  }

  Future<int> insert(Map<String, dynamic> data) async {
    final dbClient = await db;
    return await dbClient.insert(
      'individu',
      data,
      conflictAlgorithm: ConflictAlgorithm.abort, // gagal kalau duplikat
    );
  }

  Future<int> getJumlah() async {
    final dbClient = await db;
    final result = await dbClient.rawQuery(
      'SELECT COUNT(*) as total FROM individu',
    );
    int count = Sqflite.firstIntValue(result) ?? 0;
    return count;
  }

  Future<List<Map<String, dynamic>>> get() async {
    final dbClient = await db;
    return await dbClient.query("individu", orderBy: "nama ASC");
  }

  /// Ambil semua data individu
  Future<List<Map<String, dynamic>>> getAll() async {
    final dbClient = await db;
    return await dbClient.query("individu", orderBy: 'id DESC');
  }

  /// Ambil detail individu berdasarkan id
  Future<Map<String, dynamic>?> view(int id) async {
    final dbClient = await db;
    final result = await dbClient.query(
      "individu",
      where: "id = ?",
      whereArgs: [id],
      limit: 1,
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  Future<int> update(Map<String, dynamic> data, int id) async {
    final dbClient = await db;
    return await dbClient.update(
      "individu",
      data,
      where: "id = ?",
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final dbClient = await db;

    // Ambil nik dulu
    final result = await dbClient.query(
      "individu",
      columns: ["nik"],
      where: "id = ?",
      whereArgs: [id],
    );

    if (result.isEmpty) return 0;

    final nik = result.first["nik"] as String;

    // Hapus individu -> otomatis hapus kunjungan via ON DELETE CASCADE
    return await dbClient.delete(
      "individu",
      where: "nik = ?",
      whereArgs: [nik],
    );
  }

  static String idDate(String tanggal) {
    final DateTime date = DateTime.parse(tanggal);
    final DateFormat formatter = DateFormat('d MMMM yyyy', 'id_ID');
    return formatter.format(date);
  }

  static String toDbDate(DateTime dt) {
    final y = dt.year.toString();
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return "$y-$m-$d";
  }

  /// Parse dari string "YYYY-MM-DD" ke DateTime
  static DateTime? fromDbDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return null;
    try {
      return DateTime.parse(dateStr); // aman untuk format ISO 8601
    } catch (_) {
      return null;
    }
  }
}
