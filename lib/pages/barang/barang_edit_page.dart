import 'package:flutter/material.dart';
import '../../models/barang.dart';
import '../../services/barang_service.dart';

class BarangEditPage extends StatefulWidget {
  final Barang barang;
  const BarangEditPage({super.key, required this.barang});

  @override
  State<BarangEditPage> createState() => _BarangEditPageState();
}

class _BarangEditPageState extends State<BarangEditPage> {
  final nama = TextEditingController();
  final stok = TextEditingController();
  final harga = TextEditingController();

  final service = BarangService();

  @override
  void initState() {
    super.initState();
    nama.text = widget.barang.nama;
    stok.text = widget.barang.stok.toString();
    harga.text = widget.barang.harga.toString();
  }

  Future simpan() async {
    await service.edit(
      widget.barang.id,
      Barang(
        id: widget.barang.id,
        nama: nama.text,
        stok: int.parse(stok.text),
        harga: int.parse(harga.text),
      ),
    );

    Navigator.pop(context); // kembali ke daftar barang
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Edit Barang")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nama,
              decoration: const InputDecoration(labelText: "Nama Barang"),
            ),
            TextField(
              controller: stok,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Stok"),
            ),
            TextField(
              controller: harga,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Harga"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: simpan,
              child: const Text("Simpan Perubahan"),
            ),
          ],
        ),
      ),
    );
  }
}
