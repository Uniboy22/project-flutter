import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StokKeluarPage extends StatefulWidget {
  const StokKeluarPage({super.key});

  @override
  State<StokKeluarPage> createState() => _StokKeluarPageState();
}

class _StokKeluarPageState extends State<StokKeluarPage> {
  String? selectedBarang;
  int? stokSaatIni;

  final _jumlah = TextEditingController();
  bool loading = false;

  // 🔥 Ambil daftar barang dari Firestore
  Stream<List<Map<String, dynamic>>> getBarangList() {
    return FirebaseFirestore.instance
        .collection("barang")
        .orderBy("nama")
        .snapshots()
        .map(
          (snap) => snap.docs.map((d) => {...d.data(), "id": d.id}).toList(),
        );
  }

  // 🔥 Simpan riwayat stok keluar
  Future simpan() async {
    if (selectedBarang == null || _jumlah.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Lengkapi semua data")));
      return;
    }

    setState(() => loading = true);

    try {
      final jumlahKeluar = int.parse(_jumlah.text);

      if (jumlahKeluar > stokSaatIni!) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Stok tidak cukup")));
        setState(() => loading = false);
        return;
      }

      // Ambil ID barang
      final barangQuery = await FirebaseFirestore.instance
          .collection("barang")
          .where("nama", isEqualTo: selectedBarang)
          .limit(1)
          .get();

      final barangId = barangQuery.docs.first.id;

      // Update stok
      await FirebaseFirestore.instance
          .collection("barang")
          .doc(barangId)
          .update({"stok": stokSaatIni! - jumlahKeluar});

      // Simpan riwayat stok keluar
      await FirebaseFirestore.instance.collection("stok_keluar_history").add({
        "nama": selectedBarang,
        "jumlah": jumlahKeluar,
        "timestamp": DateTime.now(),
      });

      if (!mounted) return;

      // 🔥 Notifikasi berhasil
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Stok keluar berhasil disimpan"),
          backgroundColor: Colors.green,
        ),
      );

      // Reset form
      _jumlah.clear();
      selectedBarang = null;
      stokSaatIni = null;
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal menyimpan: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Stok Keluar")),
      body: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔥 Dropdown searchable
            StreamBuilder<List<Map<String, dynamic>>>(
              stream: getBarangList(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final barangList = snap.data!;

                return Autocomplete<String>(
                  optionsBuilder: (text) {
                    if (text.text.isEmpty) {
                      return barangList.map((e) => e["nama"].toString());
                    }
                    return barangList
                        .map((e) => e["nama"].toString())
                        .where(
                          (nama) => nama.toLowerCase().contains(
                            text.text.toLowerCase(),
                          ),
                        );
                  },
                  onSelected: (value) {
                    setState(() {
                      selectedBarang = value;
                      stokSaatIni = barangList.firstWhere(
                        (e) => e["nama"] == value,
                      )["stok"];
                    });
                  },
                  fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                    controller.text = selectedBarang ?? "";
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: InputDecoration(
                        labelText: "Nama Barang",
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onChanged: (v) {
                        selectedBarang = v;
                      },
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 15),

            // 🔥 Tampilkan stok saat ini
            if (stokSaatIni != null)
              Text(
                "Stok Tersedia: $stokSaatIni",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),

            const SizedBox(height: 20),

            TextField(
              controller: _jumlah,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Jumlah Keluar",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 25),

            loading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: simpan,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.deepPurple,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 30,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      "Simpan",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
