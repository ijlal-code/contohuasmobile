import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:unsulbar_mk/model/produkModel.dart';
import 'package:unsulbar_mk/view/tambahProduk.dart';
import '../model/api.dart';

class Produk extends StatefulWidget {
  const Produk({super.key});

  @override
  State<Produk> createState() => _ProdukState();
}

class _ProdukState extends State<Produk> {
  late Future<List<FilmModel>> futureFilm;

  @override
  void initState() {
    super.initState();
    futureFilm = fetchFilm();
  }

  Future<List<FilmModel>> fetchFilm() async {
    final response = await http.get(Uri.parse(BaseUrl.lihatProduk));

    if (response.statusCode == 200) {
      List jsonResponse = jsonDecode(response.body);
      return jsonResponse
          .map((data) => FilmModel.fromJson(data))
          .toList();
    } else {
      throw Exception("Gagal memuat data film");
    }
  }

  Future<void> deleteFilm(String id) async {
    final response = await http.post(
      Uri.parse(BaseUrl.hapusProduk),
      body: {"id": id},
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      if (res["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Film berhasil dihapus")),
        );
        // Refresh list
        setState(() {
          futureFilm = fetchFilm();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Gagal hapus: ${res['message']}")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Gagal menghubungi server")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const TambahProduk()),
          );

          if (result == true) {
            setState(() {
              futureFilm = fetchFilm();
            });
          }
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<FilmModel>>(
        future: futureFilm,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Text(
                "Gagal memuat data.\n${snapshot.error}",
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            // Tidak ada data
            return const Center(
              child: Text(
                "Belum ada film.",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          // Tampil List Film
          final list = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final p = list[i];
              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(Icons.movie, color: Colors.blue),
                  ),
                  title: Text(
                    p.judul,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text("Rating: ${p.rating}/10"),
                      Text("Tahun Rilis: ${p.tahun}"),
                      const SizedBox(height: 6),
                      Text("Ditambahkan oleh: ${p.namaUser} - ${p.createdDate}"),
                    ],
                  ),
                  // tombol aksi edit & hapus
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Edit
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => TambahProduk(
                                produk: p, // kirim data untuk diedit
                              ),
                            ),
                          ).then((value) {
                            setState(() {
                              futureFilm = fetchFilm();
                            });
                          });
                        },
                      ),

                      // Tombol Delete
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          final confirm = await showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text("Hapus Film"),
                              content: Text(
                                  "Apakah Anda yakin ingin menghapus '${p.judul}'?"),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text("Batal")),
                                TextButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    child: const Text("Hapus")),
                              ],
                            ),
                          );
                          if (confirm == true) {
                            deleteFilm(p.id);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
