import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/api.dart';
import '../model/produkModel.dart';

class TambahProduk extends StatefulWidget {
  final FilmModel? produk; // <-- untuk edit

  const TambahProduk({super.key, this.produk});

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

class _TambahProdukState extends State<TambahProduk> {
  final _key = GlobalKey<FormState>();

  // Controller untuk isi form
  final TextEditingController judulC = TextEditingController();
  final TextEditingController ratingC = TextEditingController();
  final TextEditingController tahunC = TextEditingController();

  String? idUser;

  // Ambil user ID dari SharedPreferences
  getPref() async {
    SharedPreferences pref = await SharedPreferences.getInstance();
    setState(() {
      idUser = pref.getString("id");
    });
  }

  @override
  void initState() {
    super.initState();
    getPref();

    // Jika MODE EDIT → isi form dari data film
    if (widget.produk != null) {
      judulC.text = widget.produk!.judul;
      ratingC.text = widget.produk!.rating;
      tahunC.text = widget.produk!.tahun;
    }
  }

  // Validasi form
  void check() {
    final form = _key.currentState;
    if (form != null && form.validate()) {
      if (widget.produk == null) {
        addProduk(); // mode tambah
      } else {
        editProduk(); // mode edit
      }
    }
  }

  // ==============================
  //   API TAMBAH FILM
  // ==============================
  addProduk() async {
    final response = await http.post(
      Uri.parse(BaseUrl.addProduk),
      body: {
        'judul_film': judulC.text,
        'rating': ratingC.text,
        'tahun_rilis': tahunC.text,
        'idUser': idUser ?? "",
      },
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      if (res['flag'] == 1) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Film berhasil ditambahkan")));
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(res['message'])));
      }
    }
  }

  // ==============================
  //   API UPDATE FILM
  // ==============================
  editProduk() async {
    final response = await http.post(
      Uri.parse(BaseUrl.editProduk),
      body: {
        'id': widget.produk!.id,
        'judul_film': judulC.text,
        'rating': ratingC.text,
        'tahun_rilis': tahunC.text,
      },
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      if (res['status'] == "success") {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Film berhasil diperbarui")));
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(res['message'])));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isEdit = widget.produk != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? "Edit Film" : "Tambah Film"),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: judulC,
              validator: (e) => e!.isEmpty ? "Masukkan judul film" : null,
              decoration: const InputDecoration(labelText: "Judul Film"),
            ),
            TextFormField(
              controller: ratingC,
              keyboardType: TextInputType.number,
              validator: (e) => e!.isEmpty ? "Masukkan rating (1-10)" : null,
              decoration: const InputDecoration(labelText: "Rating (1-10)"),
            ),
            TextFormField(
              controller: tahunC,
              keyboardType: TextInputType.number,
              validator: (e) => e!.isEmpty ? "Masukkan tahun rilis" : null,
              decoration: const InputDecoration(labelText: "Tahun Rilis"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: check,
              child: Text(isEdit ? "UPDATE" : "SUBMIT"),
            ),
          ],
        ),
      ),
    );
  }
}
