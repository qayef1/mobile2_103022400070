import 'package:get/get.dart';
import 'package:tugas_103022400070/data/dao/barang_dao.dart';
import 'package:tugas_103022400070/data/database/db_helper.dart';
import 'package:tugas_103022400070/data/repo/barang_repo.dart';
import 'package:tugas_103022400070/presentation/controller/barang_contoller.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(DbHelper());
    Get.put(BarangDao(dbHelper: Get.find<DbHelper>()));
    Get.put<BarangRepo>(BarangRepoImpl(dao: Get.find<BarangDao>()));
    Get.put(BarangContoller(repo: Get.find<BarangRepo>()));
  }
}
