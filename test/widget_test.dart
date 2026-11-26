import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:tugas_103022400070/data/repo/barang_repo.dart';
import 'package:tugas_103022400070/model/Barang.dart';
import 'package:tugas_103022400070/presentation/controller/barang_contoller.dart';
import 'package:tugas_103022400070/presentation/pages/barang_page.dart';

class FakeBarangRepo implements BarangRepo {
  FakeBarangRepo(List<Barang> items) : items = List.of(items);

  final List<Barang> items;
  bool gagalSimpan = false;
  int nextId = 1;

  @override
  Future<List<Barang>> getAll() async => List.of(items);

  @override
  Future<int> insert(Barang barang) async {
    if (gagalSimpan) throw Exception("Gagal menyimpan");
    final id = nextId++;
    items.add(barang.copyWith(id: id));
    return id;
  }

  @override
  Future<int> update(Barang barang) async {
    final index = items.indexWhere((item) => item.id == barang.id);
    if (index == -1) return 0;
    items[index] = barang;
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    final index = items.indexWhere((item) => item.id == id);
    if (index == -1) return 0;
    items.removeAt(index);
    return 1;
  }
}

void main() {
  tearDown(Get.reset);

  Future<void> bukaHalaman(WidgetTester tester, FakeBarangRepo repo) async {
    await tester.pumpWidget(
      GetMaterialApp(
        initialBinding: BindingsBuilder(() {
          Get.put(BarangContoller(repo: repo));
        }),
        home: const BarangPage(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('menampilkan barang dari repository', (tester) async {
    await bukaHalaman(
      tester,
      FakeBarangRepo([Barang(id: 1, nama: 'Buku', harga: 5000, stok: 2)]),
    );

    expect(find.text('Buku'), findsOneWidget);
    expect(find.text('5000 | Stok: 2'), findsOneWidget);
  });

  testWidgets('menambah, mengubah, dan menghapus barang', (tester) async {
    final repo = FakeBarangRepo([]);
    await bukaHalaman(tester, repo);
    expect(find.text('Belum ada data'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah barang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Nama tidak boleh kosong'), findsOneWidget);
    expect(find.text('Masukkan angka 0 atau lebih'), findsNWidgets(2));

    await tester.enterText(find.byType(TextFormField).at(0), '  Buku  ');
    await tester.enterText(find.byType(TextFormField).at(1), '-1');
    await tester.enterText(find.byType(TextFormField).at(2), 'abc');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Masukkan angka 0 atau lebih'), findsNWidgets(2));
    expect(repo.items, isEmpty);

    await tester.enterText(find.byType(TextFormField).at(1), '5000');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Buku'), findsOneWidget);
    expect(find.text('5000 | Stok: 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit barang'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Pensil');
    await tester.enterText(find.byType(TextFormField).at(1), '3000');
    await tester.enterText(find.byType(TextFormField).at(2), '0');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();
    expect(find.text('Buku'), findsNothing);
    expect(find.text('Pensil'), findsOneWidget);
    expect(find.text('3000 | Stok: 0'), findsOneWidget);
    expect(repo.items.single.id, 1);

    await tester.tap(find.byTooltip('Hapus barang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(find.text('Pensil'), findsOneWidget);

    await tester.tap(find.byTooltip('Hapus barang'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada data'), findsOneWidget);
    expect(repo.items, isEmpty);
  });

  testWidgets('form tetap terbuka jika penyimpanan gagal', (tester) async {
    final repo = FakeBarangRepo([])..gagalSimpan = true;
    await bukaHalaman(tester, repo);
    await tester.tap(find.byTooltip('Tambah barang'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Buku');
    await tester.enterText(find.byType(TextFormField).at(1), '5000');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Barang'), findsOneWidget);
    expect(find.textContaining('Gagal menambahkan barang'), findsOneWidget);
    expect(repo.items, isEmpty);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
