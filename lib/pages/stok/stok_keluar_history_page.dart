import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class StokKeluarHistoryPage extends StatefulWidget {
  const StokKeluarHistoryPage({super.key});

  @override
  State<StokKeluarHistoryPage> createState() => _StokKeluarHistoryPageState();
}

class _StokKeluarHistoryPageState extends State<StokKeluarHistoryPage> {
  DateTime? startDate;
  DateTime? endDate;

  final format = DateFormat("dd MMM yyyy • HH:mm");

  Future<QuerySnapshot> getFilteredData() async {
    final ref = FirebaseFirestore.instance
        .collection("stok_keluar_history")
        .orderBy("timestamp", descending: true);

    if (startDate != null && endDate != null) {
      // Tambah jam 23:59 agar tanggal akhir ikut masuk
      final endFixed = endDate!.add(const Duration(hours: 23, minutes: 59));

      return ref
          .where(
            "timestamp",
            isGreaterThanOrEqualTo: Timestamp.fromDate(startDate!),
          )
          .where("timestamp", isLessThanOrEqualTo: Timestamp.fromDate(endFixed))
          .get();
    }

    return ref.get();
  }

  Future pilihTanggalMulai() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pilih != null) {
      setState(() {
        startDate = pilih;
      });
    }
  }

  Future pilihTanggalAkhir() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pilih != null) {
      setState(() {
        endDate = pilih;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF3EFFF),
      appBar: AppBar(
        title: const Text("Riwayat Stok Keluar"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),

      body: Column(
        children: [
          // ======================== FILTER UI =========================
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: pilihTanggalMulai,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.deepPurple),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        startDate == null
                            ? "Tanggal Mulai"
                            : DateFormat("dd MMM yyyy").format(startDate!),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: pilihTanggalAkhir,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.deepPurple),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        endDate == null
                            ? "Tanggal Akhir"
                            : DateFormat("dd MMM yyyy").format(endDate!),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // ===================== DATA LIST ============================
          Expanded(
            child: FutureBuilder<QuerySnapshot>(
              future: getFilteredData(),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snap.data!.docs;

                if (docs.isEmpty) {
                  return const Center(
                    child: Text(
                      "Tidak ada data pada rentang tanggal ini",
                      style: TextStyle(color: Colors.black54),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final item = docs[i];
                    final nama = item["nama"];
                    final jumlah = item["jumlah"];
                    final time = item["timestamp"].toDate();

                    return Card(
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: const CircleAvatar(
                          backgroundColor: Colors.deepPurple,
                          child: Icon(Icons.logout, color: Colors.white),
                        ),
                        title: Text(
                          nama,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          "Jumlah: $jumlah\n${format.format(time)}",
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
