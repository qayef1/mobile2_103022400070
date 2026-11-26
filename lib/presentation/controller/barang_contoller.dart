import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tugas_103022400070/data/repo/barang_repo.dart';
import 'package:tugas_103022400070/model/Barang.dart';

class BarangContoller extends GetxController {
  final BarangRepo repo;

  BarangContoller({required this.repo});

  var listBarang = <Barang>[].obs;

  @override
  void onInit() {
    super.onInit();
    getBarang();
  }

  Future<void> getBarang() async {
    try {
      listBarang.value = await repo.getAll();
    } catch (e) {
      Get.snackbar(
        "Error",
        "Gagal mengambil barang: $e",
        backgroundColor: Colors.red,
      );
    }
  }

  Future<bool> tambahBarang(Barang barang) async {
    try {
      await repo.insert(barang);
    } catch (e) {
      Get.snackbar(
        "Error",
        "Gagal menambahkan barang: $e",
        backgroundColor: Colors.red,
      );
      return false;
    }
    await getBarang();
    return true;
  }

  Future<bool> ubahBarang(Barang barang) async {
    try {
      final jumlah = await repo.update(barang);
      if (jumlah == 0) {
        throw StateError("Barang tidak ditemukan");
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Gagal mengubah barang: $e",
        backgroundColor: Colors.red,
      );
      return false;
    }
    await getBarang();
    return true;
  }

  Future<void> hapusBarang(int id) async {
    try {
      final jumlah = await repo.delete(id);
      if (jumlah == 0) {
        throw StateError("Barang tidak ditemukan");
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Gagal menghapus barang: $e",
        backgroundColor: Colors.red,
      );
      return;
    }
    await getBarang();
  }
}
