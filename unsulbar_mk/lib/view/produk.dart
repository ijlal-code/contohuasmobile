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
  late Future<List<ProdukModel>> futureProduk;

  @override
  void initState() {
    super.initState();
    futureProduk = fetchProduk();
  }

  Future<List<ProdukModel>> fetchProduk() async {
    final response = await http.get(Uri.parse(BaseUrl.lihatProduk));

    if (response.statusCode == 200) {
      List jsonResponse = jsonDecode(response.body);
      return jsonResponse
          .map((data) => ProdukModel.fromJson(data))
          .toList();
    } else {
      throw Exception("Gagal memuat data produk");
    }
  }

  String formatRupiah(String v) {
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return "Rp 0";
    final chars = digits.split('').reversed.toList();
    final parts = <String>[];
    for (var i = 0; i < chars.length; i += 3) {
      parts.add(chars.skip(i).take(3).toList().reversed.join());
    }
    return 'Rp ${parts.reversed.join('.') }';
  }
  
  Future<void> deleteProduk(String id) async {
    final response = await http.post(
      Uri.parse(BaseUrl.hapusProduk),
      body: {"id": id},
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      if (res["status"] == "success") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Produk berhasil dihapus")),
        );
        // Refresh list
        setState(() {
          futureProduk = fetchProduk();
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
              futureProduk = fetchProduk();
            });
          }
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<ProdukModel>>(
        future: futureProduk,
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
                "Belum ada produk.",
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          // Tampil List Produk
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
                    child: Text(
                      p.namaProduk.isNotEmpty ? p.namaProduk[0].toUpperCase() : '?',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    p.namaProduk,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 6),
                      Text("Qty: ${p.qtyProduk}"),
                      Text("Harga: ${formatRupiah(p.hargaProduk)}"),
                      const SizedBox(height: 6),
                      Text("Oleh: ${p.namaUser} - ${p.createdDate}"),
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
                              futureProduk = fetchProduk();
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
                              title: const Text("Hapus Produk"),
                              content: Text(
                                  "Apakah Anda yakin ingin menghapus '${p.namaProduk}'?"),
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
                            deleteProduk(p.id);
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
