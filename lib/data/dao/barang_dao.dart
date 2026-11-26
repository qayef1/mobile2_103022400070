import 'package:tugas_103022400070/data/database/db_helper.dart';
import 'package:tugas_103022400070/model/Barang.dart';

class BarangDao {
  final DbHelper _dbHelper;

  BarangDao({required DbHelper dbHelper}) : _dbHelper = dbHelper;

  static const _table = DbHelper.tableBarang;

  Future<int> insert(Barang barang) async {
    final db = await _dbHelper.database;
    return db.insert(_table, barang.toMap());
  }

  Future<List<Barang>> getAll() async {
    final db = await _dbHelper.database;
    final barang = await db.query(_table, orderBy: 'nama DESC');
    return barang.map(Barang.fromMap).toList();
  }

  Future<int> update(Barang barang) async {
    final db = await _dbHelper.database;
    return db.update(
      _table,
      barang.toMap(),
      where: 'id = ?',
      whereArgs: [barang.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _dbHelper.database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
