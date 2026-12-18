import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:inventory_app/models/barang.dart';

class BarangService {
  final barang = FirebaseFirestore.instance.collection("barang");

  // Tambah atau update stok barang
  Future tambahStok(String nama, int jumlah) async {
    final query = await barang.where("nama", isEqualTo: nama).get();

    if (query.docs.isNotEmpty) {
      // Jika barang sudah ada → stok ditambah
      final doc = query.docs.first;
      int stokLama = doc["stok"];
      await barang.doc(doc.id).update({
        "stok": stokLama + jumlah,
        "updated_at": DateTime.now(),
      });
    } else {
      // Jika barang baru → buat barang baru
      await barang.add({
        "nama": nama,
        "stok": jumlah,
        "created_at": DateTime.now(),
        "updated_at": DateTime.now(),
      });
    }
  }

  Future<void> edit(String id, Barang barang) async {}

  Future<void> tambah(Barang barangBaru) async {}
}
