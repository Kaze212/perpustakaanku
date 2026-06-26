import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'perpustakaan.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        // TABLE BUKU
        await db.execute('''
          CREATE TABLE buku (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT NOT NULL,
            pengarang TEXT DEFAULT '',
            tahun TEXT DEFAULT '',
            genre TEXT DEFAULT ''
          )
        ''');

        // TABLE ANGGOTA
        await db.execute('''
          CREATE TABLE anggota (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama TEXT NOT NULL,
            nim TEXT DEFAULT '',
            jurusan TEXT DEFAULT '',
            no_hp TEXT DEFAULT ''
          )
        ''');

        // INSERT DEFAULT BUKU
        final defaultBuku = [
          {'judul': 'Laskar Pelangi', 'pengarang': 'Andrea Hirata', 'tahun': '2005', 'genre': 'Fiksi'},
          {'judul': 'Bumi Manusia', 'pengarang': 'Pramoedya Ananta Toer', 'tahun': '1980', 'genre': 'Sejarah'},
          {'judul': 'Negeri 5 Menara', 'pengarang': 'Ahmad Fuadi', 'tahun': '2009', 'genre': 'Fiksi'},
          {'judul': 'Perahu Kertas', 'pengarang': 'Dee Lestari', 'tahun': '2009', 'genre': 'Romansa'},
        ];
        for (final b in defaultBuku) {
          await db.insert('buku', b);
        }
      },
    );
  }

  // =====================================================
  // BUKU
  // =====================================================

  Future<List<Buku>> getAllBuku() async {
    final db = await database;
    final result = await db.query('buku');
    return result.map((e) => Buku.fromMap(e)).toList();
  }

  Future<Buku?> getBukuById(int id) async {
    final db = await database;
    final result = await db.query('buku', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    return Buku.fromMap(result.first);
  }

  Future<int> insertBuku(Buku buku) async {
    final db = await database;
    return await db.insert('buku', buku.toMap());
  }

  Future<int> updateBuku(Buku buku) async {
    final db = await database;
    return await db.update('buku', buku.toMap(), where: 'id = ?', whereArgs: [buku.id]);
  }

  Future<int> deleteBuku(int id) async {
    final db = await database;
    return await db.delete('buku', where: 'id = ?', whereArgs: [id]);
  }

  // =====================================================
  // ANGGOTA
  // =====================================================

  Future<List<Anggota>> getAllAnggota() async {
    final db = await database;
    final result = await db.query('anggota');
    return result.map((e) => Anggota.fromMap(e)).toList();
  }

  Future<int> insertAnggota(Anggota anggota) async {
    final db = await database;
    return await db.insert('anggota', anggota.toMap());
  }

  Future<int> updateAnggota(Anggota anggota) async {
    final db = await database;
    return await db.update('anggota', anggota.toMap(), where: 'id = ?', whereArgs: [anggota.id]);
  }

  Future<int> deleteAnggota(int id) async {
    final db = await database;
    return await db.delete('anggota', where: 'id = ?', whereArgs: [id]);
  }
}

// =====================================================
// MODEL BUKU
// =====================================================

class Buku {
  final int? id;
  final String judul;
  final String pengarang;
  final String tahun;
  final String genre;

  Buku({
    this.id,
    required this.judul,
    required this.pengarang,
    required this.tahun,
    required this.genre,
  });

  factory Buku.fromMap(Map<String, dynamic> map) {
    return Buku(
      id: map['id'],
      judul: map['judul'],
      pengarang: map['pengarang'] ?? '',
      tahun: map['tahun'] ?? '',
      genre: map['genre'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'judul': judul,
      'pengarang': pengarang,
      'tahun': tahun,
      'genre': genre,
    };
  }
}

// =====================================================
// MODEL ANGGOTA
// =====================================================

class Anggota {
  final int? id;
  final String nama;
  final String nim;
  final String jurusan;
  final String noHp;

  Anggota({
    this.id,
    required this.nama,
    required this.nim,
    required this.jurusan,
    required this.noHp,
  });

  factory Anggota.fromMap(Map<String, dynamic> map) {
    return Anggota(
      id: map['id'],
      nama: map['nama'],
      nim: map['nim'] ?? '',
      jurusan: map['jurusan'] ?? '',
      noHp: map['no_hp'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'nim': nim,
      'jurusan': jurusan,
      'no_hp': noHp,
    };
  }
}
