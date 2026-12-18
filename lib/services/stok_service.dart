import 'package:cloud_firestore/cloud_firestore.dart';

class StokService {
  final firestore = FirebaseFirestore.instance;

  // ============================
  // SIMPAN STOK MASUK
  // ============================
  Future tambahStokMasuk(String nama, int jumlah) async {
    await firestore.collection('stok_masuk_history').add({
      "nama": nama,
      "jumlah": jumlah,
      "timestamp": DateTime.now(),
    });
  }

  // ============================
  // SIMPAN STOK KELUAR
  // ============================
  Future tambahStokKeluar(String nama, int jumlah) async {
    await firestore.collection('stok_keluar_history').add({
      "nama": nama,
      "jumlah": jumlah,
      "timestamp": DateTime.now(),
    });
  }

  // ============================
  // AMBIL RIWAYAT STOK MASUK
  // ============================
  Stream<QuerySnapshot> getHistoryMasuk() {
    return firestore
        .collection('stok_masuk_history')
        .orderBy("timestamp", descending: true)
        .snapshots();
  }

  // ============================
  // AMBIL RIWAYAT STOK KELUAR
  // ============================
  Stream<QuerySnapshot> getHistoryKeluar() {
    return firestore
        .collection('stok_keluar_history')
        .orderBy("timestamp", descending: true)
        .snapshots();
  }
}
