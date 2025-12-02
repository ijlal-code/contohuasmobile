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

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

enum LoginStatus {
  notSignIn, signIn
}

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
        print(pesan);
      } else {
        print(pesan);
      }
    } else {
      print('Login failed. Status code: ${response.statusCode}');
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
      //preferences.setInt("flag", 0);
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

  @override
  Widget build(BuildContext context) {
    switch (_loginStatus) {
      case LoginStatus.notSignIn:
        return Scaffold(
          appBar: AppBar(title: const Text("Login")),
          body: Form(
            key: _key,
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                TextFormField(
                  validator: (e) {
                    if (e == null || e.isEmpty) {
                      return "Silahkan masukkan username";
                    }
                    return null;
                  },
                  onSaved: (e) => username = e,
                  decoration: const InputDecoration(labelText: "Username"),
                ),
                TextFormField(
                  validator: (e) {
                    if (e == null || e.isEmpty) {
                      return "Silahkan masukkan password";
                    }
                    return null;
                  },
                  obscureText: viewPass,
                  onSaved: (e) => password = e,
                  decoration: InputDecoration(
                    labelText: "Password",
                    suffixIcon: IconButton(
                      icon: Icon(
                        viewPass ? Icons.visibility : Icons.visibility_off,
                      ),
                      onPressed: showHide,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: check,
                  child: const Text("Login"),
                ),
                const SizedBox(height: 20),
                InkWell(
                  onTap: () {
                    Navigator.of(context).push(MaterialPageRoute(builder: (context) => Register()));
                  },
                  child: const Text("Create a new account", textAlign: TextAlign.center),
                ),
              ],
            ),
          ),
        );
        // ignore: dead_code
        break;
      case LoginStatus.signIn:
        return MenuUtama(logOut: logOut);
        // ignore: dead_code
        break;
    }
    
  }
}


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
        print(pesan);
      } else {
        print(pesan);
      }
    } else {
      print('Register failed. Status code: ${response.statusCode}');
    }

  }

  bool viewPass = true;
  void showHide() {
    setState(() {
      viewPass = !viewPass;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Register")),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            TextFormField(
              validator: (e) {
                if (e == null || e.isEmpty) {
                  return "Silahkan masukkan nama lengkap";
                }
                return null;
              },
              onSaved: (e) => nama = e,
              decoration: const InputDecoration(labelText: "Nama Lengkap"),
            ),
            TextFormField(
              validator: (e) {
                if (e == null || e.isEmpty) {
                  return "Silahkan masukkan username";
                }
                return null;
              },
              onSaved: (e) => username = e,
              decoration: const InputDecoration(labelText: "Username"),
            ),
            TextFormField(
              validator: (e) {
                if (e == null || e.isEmpty) {
                  return "Silahkan masukkan password";
                }
                return null;
              },
              obscureText: viewPass,
              onSaved: (e) => password = e,
              decoration: InputDecoration(
                labelText: "Password",
                suffixIcon: IconButton(
                  icon: Icon(
                    viewPass ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: showHide,
                ),
              ),
            ),
            const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: check,
                  child: const Text("Register"),
                ),
          ],
        ),
      ),
    );
  }
}


class MenuUtama extends StatefulWidget {
  final VoidCallback logOut;

  const MenuUtama({super.key, required this.logOut});
  //const MenuUtama(this.logOut);

  @override
  State<MenuUtama> createState() => _MenuUtamaState();
}

class _MenuUtamaState extends State<MenuUtama> {
  void doLogout() {
    widget.logOut();
  }

  late TabController tabController;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3, 
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Contoh Aplikasi"),
          actions: [
            IconButton(
              onPressed: () {
                doLogout();
              }, 
              icon: const Icon(Icons.lock_open)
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
          indicator: UnderlineTabIndicator(
            borderSide: BorderSide(style: BorderStyle.none)
          ),
          tabs: [
            Tab(
              icon: Icon(Icons.home),
              text: "Home",
            ),
            Tab(
              icon: Icon(Icons.apps),
              text: "Product",
            ),
            Tab(
              icon: Icon(Icons.account_circle),
              text: "Profile",
            )
          ]
        )
      )
    );
  }
}

