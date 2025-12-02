class FilmModel {
  final String id;
  final String judul;
  final String rating;
  final String tahun;
  final String idUser;
  final String namaUser;
  final String createdDate;

  FilmModel({
    required this.id,
    required this.judul,
    required this.rating,
    required this.tahun,
    required this.idUser,
    required this.namaUser,
    required this.createdDate,
  });

  factory FilmModel.fromJson(Map<String, dynamic> json) {
    return FilmModel(
      id: json['id'].toString(),
      judul: json['judul_film'] ?? "",
      rating: json['rating']?.toString() ?? "",
      tahun: json['tahun_rilis']?.toString() ?? "",
      idUser: json['id_user'].toString(),
      namaUser: json['nama_user'] ?? "",
      createdDate: json['created_date'] ?? "",
    );
  }
}
