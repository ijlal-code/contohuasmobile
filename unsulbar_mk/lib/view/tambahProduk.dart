import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/api.dart';
import '../model/produkModel.dart';

class TambahProduk extends StatefulWidget {
  final ProdukModel? produk; // <-- untuk edit

  const TambahProduk({super.key, this.produk});

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

class _TambahProdukState extends State<TambahProduk> {
  final _key = GlobalKey<FormState>();

  // Controller untuk isi form
  final TextEditingController namaC = TextEditingController();
  final TextEditingController qtyC = TextEditingController();
  final TextEditingController hargaC = TextEditingController();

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

    // Jika MODE EDIT → isi form dari data produk
    if (widget.produk != null) {
      namaC.text = widget.produk!.namaProduk;
      qtyC.text = widget.produk!.qtyProduk;
      hargaC.text = widget.produk!.hargaProduk;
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
  //   API TAMBAH PRODUK
  // ==============================
  addProduk() async {
    final response = await http.post(
      Uri.parse(BaseUrl.addProduk),
      body: {
        'namaProduk': namaC.text,
        'qtyProduk': qtyC.text,
        'hargaProduk': hargaC.text,
        'idUser': idUser ?? "",
      },
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      if (res['flag'] == 1) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Produk berhasil ditambahkan")));
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(res['message'])));
      }
    }
  }

  // ==============================
  //   API UPDATE PRODUK
  // ==============================
  editProduk() async {
    final response = await http.post(
      Uri.parse(BaseUrl.editProduk),
      body: {
        'id': widget.produk!.id,
        'namaProduk': namaC.text,
        'qtyProduk': qtyC.text,
        'hargaProduk': hargaC.text,
      },
    );

    if (response.statusCode == 200) {
      final res = jsonDecode(response.body);
      if (res['status'] == "success") {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text("Produk berhasil diperbarui")));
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
        title: Text(isEdit ? "Edit Produk" : "Tambah Produk"),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: namaC,
              validator: (e) => e!.isEmpty ? "Masukkan nama produk" : null,
              decoration: const InputDecoration(labelText: "Nama Produk"),
            ),
            TextFormField(
              controller: qtyC,
              keyboardType: TextInputType.number,
              validator: (e) => e!.isEmpty ? "Masukkan qty produk" : null,
              decoration: const InputDecoration(labelText: "Qty Produk"),
            ),
            TextFormField(
              controller: hargaC,
              keyboardType: TextInputType.number,
              validator: (e) => e!.isEmpty ? "Masukkan harga produk" : null,
              decoration: const InputDecoration(labelText: "Harga Produk"),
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
