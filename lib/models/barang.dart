class Barang {
  String id;
  String nama;
  int stok;
  int harga;

  Barang({
    required this.id,
    required this.nama,
    required this.stok,
    required this.harga,
  });

  factory Barang.fromJson(Map<String, dynamic> json, String id) => Barang(
    id: id,
    nama: json['nama'],
    stok: json['stok'],
    harga: json['harga'],
  );

  Map<String, dynamic> toJson() => {'nama': nama, 'stok': stok, 'harga': harga};
}
