import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/api.dart';

class TambahProduk extends StatefulWidget {
  const TambahProduk({super.key});

  @override
  State<TambahProduk> createState() => _TambahProdukState();
}

class _TambahProdukState extends State<TambahProduk> {

  String? namaProduk;
  String? qtyProduk;
  String? hargaProduk;
  String? idUser;
  final _key = GlobalKey<FormState>();

  getPref() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    setState(() {
      idUser = preferences.getString("id");
    });
  }

  void check() {
    final form = _key.currentState;
    if (form != null && form.validate()) {
      form.save();
      addProduk();
    }
  }

  addProduk() async {
    final response = await http.post(
      Uri.parse(BaseUrl.addProduk),
      body: {
        'namaProduk': namaProduk ?? '',
        'qtyProduk': qtyProduk ?? '',
        'hargaProduk': hargaProduk ?? '',
        'idUser': idUser ?? ''
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      int flag = data['flag'];
      String pesan = data['message'];
      if (flag == 1) {
        setState(() {
          Navigator.pop(context);
        });
        print(pesan);
      } else {
        print(pesan);
      }
    } else {
      print('Submit failed. Status code: ${response.statusCode}');
    }
  }

  @override
  void initState() {
    super.initState();
    getPref();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Product"),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              validator: (e) {
                if (e == null || e.isEmpty) {
                  return "Silahkan masukkan nama produk";
                }
                return null;
              },
              onSaved: (e) => namaProduk = e,
              decoration: const InputDecoration(labelText: "Nama Produk"),
            ),
            TextFormField(
              validator: (e) {
                if (e == null || e.isEmpty) {
                  return "Silahkan masukkan qty produk";
                }
                return null;
              },
              onSaved: (e) => qtyProduk = e,
              decoration: const InputDecoration(labelText: "Qty Produk"),
            ),
            TextFormField(
              validator: (e) {
                if (e == null || e.isEmpty) {
                  return "Silahkan masukkan harga produk";
                }
                return null;
              },
              onSaved: (e) => hargaProduk = e,
              decoration: const InputDecoration(labelText: "Harga Produk"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: check,
              child: const Text("SUBMIT"),
            ),
          ]
        )
      ),
    );
  }
}