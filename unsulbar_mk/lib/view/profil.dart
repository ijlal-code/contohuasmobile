import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {
  String? id;
  String? username;
  String? nama;

  getPref() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    setState(() {
      id = preferences.getString("id") ?? 'Tidak ada ID';
      username = preferences.getString("username") ?? 'Tidak ada username';
      nama = preferences.getString("nama") ?? 'Tidak ada nama';
    });
  }

  @override
  void initState() {
    super.initState();
    getPref();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text("ID: $id \nUsername: $username \nNama: $nama"),
      ),
    );
  }
}