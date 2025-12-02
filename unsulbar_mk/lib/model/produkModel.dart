class ProdukModel {
  final String id;
  final String namaProduk;
  final String qtyProduk;
  final String hargaProduk;
  final String idUser;
  final String namaUser;
  final String createdDate;

  ProdukModel({
    required this.id,
    required this.namaProduk,
    required this.qtyProduk,
    required this.hargaProduk,
    required this.idUser,
    required this.namaUser,
    required this.createdDate,
  });

  factory ProdukModel.fromJson(Map<String, dynamic> json) {
    return ProdukModel(
      id: json['id'].toString(),
      namaProduk: json['nama_produk'] ?? "",
      qtyProduk: json['qty_produk'] ?? "",
      hargaProduk: json['harga_produk'] ?? "",
      idUser: json['id_user'].toString(),
      namaUser: json['nama_user'] ?? "",
      createdDate: json['created_date'] ?? "",
    );
  }
}
