import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class StokMasukHistoryPage extends StatefulWidget {
  const StokMasukHistoryPage({super.key});

  @override
  State<StokMasukHistoryPage> createState() => _StokMasukHistoryPageState();
}

class _StokMasukHistoryPageState extends State<StokMasukHistoryPage> {
  DateTime? startDate;
  DateTime? endDate;

  final format = DateFormat("dd MMM yyyy • HH:mm");

  // Ambil data sesuai filter
  Future<QuerySnapshot> getFilteredData() async {
    final ref = FirebaseFirestore.instance
        .collection("stok_masuk_history")
        .orderBy("timestamp", descending: true);

    if (startDate != null && endDate != null) {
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

  // Pilih tanggal mulai
  Future pilihTanggalMulai() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pilih != null) {
      setState(() => startDate = pilih);
    }
  }

  // Pilih tanggal akhir
  Future pilihTanggalAkhir() async {
    final pilih = await showDatePicker(
      context: context,
      initialDate: endDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pilih != null) {
      setState(() => endDate = pilih);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F2FF),
      appBar: AppBar(
        title: const Text("Riwayat Stok Masuk"),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 2,
      ),

      body: Column(
        children: [
          // ======================== FILTER AREA =========================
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

          // ======================== LIST DATA =========================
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

                    final String nama = item["nama"];
                    final int jumlah = item["jumlah"];
                    final DateTime time = item["timestamp"].toDate();

                    return Card(
                      elevation: 2,
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.green.shade100,
                          child: const Icon(
                            Icons.inventory_2,
                            color: Colors.green,
                          ),
                        ),
                        title: Text(
                          nama,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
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
