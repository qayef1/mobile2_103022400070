import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:tugas_103022400070/model/Barang.dart';
import 'package:tugas_103022400070/presentation/controller/barang_contoller.dart';

class BarangPage extends StatelessWidget {
  const BarangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BarangContoller>();
    return Scaffold(
      appBar: AppBar(title: const Text("Barang Home")),
      body: Column(
        children: [
          const Text("Daftar Barang"),
          Expanded(
            child: Obx(() {
              if (controller.listBarang.isEmpty) {
                return const Center(child: Text("Belum ada data"));
              }

              return ListView.builder(
                itemCount: controller.listBarang.length,
                itemBuilder: (context, index) {
                  final barang = controller.listBarang[index];
                  return Card(
                    child: ListTile(
                      title: Text(barang.nama),
                      subtitle: Text("${barang.harga} | Stok: ${barang.stok}"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: "Edit barang",
                            icon: const Icon(Icons.edit),
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) =>
                                    BarangForm(barang: barang),
                              );
                            },
                          ),
                          IconButton(
                            tooltip: "Hapus barang",
                            icon: const Icon(Icons.delete),
                            onPressed: () async {
                              final hapus = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text("Hapus barang?"),
                                  content: Text("Hapus ${barang.nama}?"),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, false),
                                      child: const Text("Batal"),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(context, true),
                                      child: const Text("Hapus"),
                                    ),
                                  ],
                                ),
                              );
                              if (hapus == true) {
                                if (barang.id == null) {
                                  Get.snackbar(
                                    "Error",
                                    "ID barang tidak ditemukan",
                                  );
                                  return;
                                }
                                await controller.hapusBarang(barang.id!);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: "Tambah barang",
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => const BarangForm(),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class BarangForm extends StatefulWidget {
  const BarangForm({super.key, this.barang});

  final Barang? barang;

  @override
  State<BarangForm> createState() => _BarangFormState();
}

class _BarangFormState extends State<BarangForm> {
  final formKey = GlobalKey<FormState>();
  final namaController = TextEditingController();
  final hargaController = TextEditingController();
  final stokController = TextEditingController();
  bool menyimpan = false;

  @override
  void initState() {
    super.initState();
    final barang = widget.barang;
    if (barang != null) {
      namaController.text = barang.nama;
      hargaController.text = barang.harga.toString();
      stokController.text = barang.stok.toString();
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    hargaController.dispose();
    stokController.dispose();
    super.dispose();
  }

  String? validasiAngka(String? nilai) {
    final angka = int.tryParse(nilai?.trim() ?? "");
    if (angka == null || angka < 0) {
      return "Masukkan angka 0 atau lebih";
    }
    return null;
  }

  Future<void> simpan() async {
    if (!formKey.currentState!.validate()) return;

    if (widget.barang != null && widget.barang!.id == null) {
      Get.snackbar("Error", "ID barang tidak ditemukan");
      return;
    }

    final barang = Barang(
      id: widget.barang?.id,
      nama: namaController.text.trim(),
      harga: int.parse(hargaController.text.trim()),
      stok: int.parse(stokController.text.trim()),
    );
    setState(() => menyimpan = true);
    final controller = Get.find<BarangContoller>();
    final berhasil = widget.barang == null
        ? await controller.tambahBarang(barang)
        : await controller.ubahBarang(barang);
    if (!mounted) return;
    if (berhasil) {
      Navigator.pop(context);
    } else {
      setState(() => menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.barang == null ? "Tambah Barang" : "Edit Barang"),
      content: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: namaController,
                decoration: const InputDecoration(labelText: "Nama"),
                validator: (nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return "Nama tidak boleh kosong";
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: hargaController,
                decoration: const InputDecoration(labelText: "Harga"),
                keyboardType: TextInputType.number,
                validator: validasiAngka,
              ),
              TextFormField(
                controller: stokController,
                decoration: const InputDecoration(labelText: "Stok"),
                keyboardType: TextInputType.number,
                validator: validasiAngka,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: menyimpan ? null : () => Navigator.pop(context),
          child: const Text("Batal"),
        ),
        TextButton(
          onPressed: menyimpan ? null : simpan,
          child: const Text("Simpan"),
        ),
      ],
    );
  }
}
