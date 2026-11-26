import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart';
import 'package:tugas_103022400070/data/dao/barang_dao.dart';
import 'package:tugas_103022400070/data/database/db_helper.dart';
import 'package:tugas_103022400070/model/Barang.dart';

class FakeDatabase extends Fake implements Database {
  String? table;
  String? where;
  List<Object?>? whereArgs;
  Map<String, Object?>? values;

  @override
  Future<int> update(
    String table,
    Map<String, Object?> values, {
    String? where,
    List<Object?>? whereArgs,
    ConflictAlgorithm? conflictAlgorithm,
  }) async {
    this.table = table;
    this.values = values;
    this.where = where;
    this.whereArgs = whereArgs;
    return 1;
  }

  @override
  Future<int> delete(
    String table, {
    String? where,
    List<Object?>? whereArgs,
  }) async {
    this.table = table;
    this.where = where;
    this.whereArgs = whereArgs;
    return 1;
  }
}

class FakeDbHelper extends DbHelper {
  FakeDbHelper(this.fakeDatabase);

  final FakeDatabase fakeDatabase;

  @override
  Future<Database> get database async => fakeDatabase;
}

void main() {
  test(
    'update dan delete hanya memilih barang dengan ID yang sesuai',
    () async {
      final db = FakeDatabase();
      final dao = BarangDao(dbHelper: FakeDbHelper(db));
      final barang = Barang(id: 5, nama: 'Buku', harga: 5000, stok: 2);

      await dao.update(barang);
      expect(db.table, 'barang');
      expect(db.values, barang.toMap());
      expect(db.where, 'id = ?');
      expect(db.whereArgs, [5]);

      await dao.delete(8);
      expect(db.table, 'barang');
      expect(db.where, 'id = ?');
      expect(db.whereArgs, [8]);
    },
  );
}
