import 'package:flutter/material.dart';
import '../../models/barang.dart';
import '../../services/barang_service.dart';

class BarangAddPage extends StatefulWidget {
  const BarangAddPage({super.key});

  @override
  State<BarangAddPage> createState() => _BarangAddPageState();
}

class _BarangAddPageState extends State<BarangAddPage> {
  final nama = TextEditingController();
  final stok = TextEditingController();
  final harga = TextEditingController();

  final service = BarangService();

  Future simpan() async {
    if (nama.text.isEmpty || stok.text.isEmpty || harga.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Semua field wajib diisi")));
      return;
    }

    final barangBaru = Barang(
      id: "", // Firestore akan membuat ID otomatis
      nama: nama.text,
      stok: int.parse(stok.text),
      harga: int.parse(harga.text),
    );

    await service.tambah(barangBaru);

    Navigator.pop(context); // kembali ke daftar barang
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Barang")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nama,
              decoration: const InputDecoration(
                labelText: "Nama Barang",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: stok,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Stok",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: harga,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: "Harga",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: simpan,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
              ),
              child: const Text("Simpan Barang"),
            ),
          ],
        ),
      ),
    );
  }
}
