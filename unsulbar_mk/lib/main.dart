// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:unsulbar_mk/view/home.dart';
import 'package:unsulbar_mk/view/produk.dart';
import 'package:unsulbar_mk/view/profil.dart';

import 'model/api.dart';


void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Login(),
  ));
}

// --- LOGIN PAGE ---
class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

enum LoginStatus { notSignIn, signIn }

class _LoginState extends State<Login> {
  LoginStatus _loginStatus = LoginStatus.notSignIn;
  String? username;
  String? password;
  final _key = GlobalKey<FormState>();

  void check() {
    final form = _key.currentState;
    if (form != null && form.validate()) {
      form.save();
      login();
    }
  }

  login() async {
    try {
      final response = await http.post(
        Uri.parse(BaseUrl.login),
        body: {
          'username': username ?? '',
          'password': password ?? '',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        int flag = data['flag'];
        String pesan = data['message'];
        String idUser = data['id'];
        String usernameUser = data['username'];
        String namaUser = data['nama'];

        if (flag == 1) {
          setState(() {
            _loginStatus = LoginStatus.signIn;
            savePref(flag, idUser, usernameUser, namaUser);
          });
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
        }
      } else {
        print('Login failed. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  bool viewPass = true;
  void showHide() {
    setState(() {
      viewPass = !viewPass;
    });
  }

  savePref(int flag, String id, String username, String nama) async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    setState(() {
      preferences.setInt("flag", flag);
      preferences.setString("id", id);
      preferences.setString("username", username);
      preferences.setString("nama", nama);
      preferences.commit();
    });
  }

  var flag;
  getPref() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    setState(() {
      flag = preferences.getInt("flag");
      _loginStatus = flag == 1 ? LoginStatus.signIn : LoginStatus.notSignIn;
    });
  }

  logOut() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    setState(() {
      preferences.remove("flag");
      preferences.commit();
      _loginStatus = LoginStatus.notSignIn;
    });
  }

  @override
  void initState() {
    super.initState();
    getPref();
  }

  // Widget Style Input biar rapi dan reusable
  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    switch (_loginStatus) {
      case LoginStatus.notSignIn:
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _key,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(Icons.movie_filter_rounded, size: 80, color: Colors.blue),
                    const SizedBox(height: 20),
                    const Text(
                      "Welcome Back",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      "Login to manage your movie catalog",
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 40),
                    
                    TextFormField(
                      validator: (e) => (e == null || e.isEmpty) ? "Masukkan username" : null,
                      onSaved: (e) => username = e,
                      decoration: _inputStyle("Username", Icons.person),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      validator: (e) => (e == null || e.isEmpty) ? "Masukkan password" : null,
                      obscureText: viewPass,
                      onSaved: (e) => password = e,
                      decoration: _inputStyle("Password", Icons.lock).copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(viewPass ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                          onPressed: showHide,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    ElevatedButton(
                      onPressed: check,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: const Text("LOGIN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don't have an account? "),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(MaterialPageRoute(builder: (context) => const Register()));
                          },
                          child: const Text(
                            "Register",
                            style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      case LoginStatus.signIn:
        return MenuUtama(logOut: logOut);
    }
  }
}

// --- REGISTER PAGE ---
class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  String? username;
  String? password;
  String? nama;
  final _key = GlobalKey<FormState>();

  void check() {
    final form = _key.currentState;
    if (form != null && form.validate()) {
      form.save();
      register();
    }
  }

  register() async {
    try {
      final response = await http.post(
        Uri.parse(BaseUrl.register),
        body: {
          'username': username ?? '',
          'password': password ?? '',
          'nama': nama ?? ''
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
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(pesan)));
        }
      } else {
        print('Register failed. Status code: ${response.statusCode}');
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  bool viewPass = true;
  void showHide() {
    setState(() {
      viewPass = !viewPass;
    });
  }

  // Reuse style yang sama agar konsisten
  InputDecoration _inputStyle(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.grey),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      filled: true,
      fillColor: Colors.grey[100],
      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _key,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  "Create Account",
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Sign up to get started",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 40),
                TextFormField(
                  validator: (e) => (e == null || e.isEmpty) ? "Masukkan nama lengkap" : null,
                  onSaved: (e) => nama = e,
                  decoration: _inputStyle("Nama Lengkap", Icons.badge),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  validator: (e) => (e == null || e.isEmpty) ? "Masukkan username" : null,
                  onSaved: (e) => username = e,
                  decoration: _inputStyle("Username", Icons.person),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  validator: (e) => (e == null || e.isEmpty) ? "Masukkan password" : null,
                  obscureText: viewPass,
                  onSaved: (e) => password = e,
                  decoration: _inputStyle("Password", Icons.lock).copyWith(
                    suffixIcon: IconButton(
                      icon: Icon(viewPass ? Icons.visibility : Icons.visibility_off, color: Colors.grey),
                      onPressed: showHide,
                    ),
                  ),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: check,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text("REGISTER", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// --- MENU UTAMA (Tidak Berubah Signifikan, hanya merapikan format) ---
class MenuUtama extends StatefulWidget {
  final VoidCallback logOut;

  const MenuUtama({super.key, required this.logOut});

  @override
  State<MenuUtama> createState() => _MenuUtamaState();
}

class _MenuUtamaState extends State<MenuUtama> {
  void doLogout() {
    widget.logOut();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, 
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Contoh Aplikasi"),
          actions: [
            IconButton(
              onPressed: doLogout, 
              icon: const Icon(Icons.logout) // Icon logout lebih umum
            )
          ],
        ),
        body: const TabBarView(
          children: [
            Home(),
            Produk(),
            Profil(),
          ]
        ),
        bottomNavigationBar: const TabBar(
          labelColor: Colors.blue,
          unselectedLabelColor: Colors.grey,
          indicatorSize: TabBarIndicatorSize.label, // Indikator lebih rapi
          indicatorColor: Colors.blue,
          tabs: [
            Tab(icon: Icon(Icons.home), text: "Home"),
            Tab(icon: Icon(Icons.apps), text: "Product"),
            Tab(icon: Icon(Icons.account_circle), text: "Profile")
          ]
        )
      )
    );
  }
}