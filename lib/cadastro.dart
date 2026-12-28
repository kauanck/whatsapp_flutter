// ignore_for_file: avoid_types_as_parameter_names, non_constant_identifier_names, strict_top_level_inference, prefer_final_fields

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/usuario.dart';

class Cadastro extends StatefulWidget {
  const Cadastro({super.key});

  @override
  State<Cadastro> createState() => _CadastroState();
}

class _CadastroState extends State<Cadastro> {

  TextEditingController _controllerNome = TextEditingController();
  TextEditingController _controllerEmail = TextEditingController();
  TextEditingController _controllerSenha = TextEditingController();
  String _mensagemErro = "";

  
void _validarCampos() {
  String nome = _controllerNome.text;
  String email = _controllerEmail.text;
  String senha = _controllerSenha.text;

  if (nome.isNotEmpty) {

    if (email.isNotEmpty && email.contains("@")) {

      if (senha.isNotEmpty && senha.length > 6) {

        setState(() {
          _mensagemErro = "";
        });

        Usuario usuario = Usuario()
          ..nome = nome
          ..email = email
          ..senha = senha;

        _cadastrarUsuario(usuario);

      } else {
        setState(() {
          _mensagemErro = "Preencha a senha! Minímo 6 caracteres";
        });
      }

    } else {
      setState(() {
        _mensagemErro = "Preencha o E-mail utilizando @";
      });
    }

  } else {
    setState(() {
      _mensagemErro = "Preencha o Nome";
    });
  }
}

_cadastrarUsuario(Usuario usuario) {

  FirebaseAuth auth = FirebaseAuth.instance;

  auth.createUserWithEmailAndPassword(
    email: usuario.email,
    password: usuario.senha,
    ).then((firebaseUser) {

      FirebaseFirestore db = FirebaseFirestore.instance;

      db.collection("usuarios")
      .doc(firebaseUser.user!.uid)
      .set(usuario.toMap());

          Navigator.pushNamedAndRemoveUntil(context, "/home", (_)=>false);

    }).catchError((error) {
      // ignore: avoid_print
      print("erro app: ${error.toString()}");
      setState(() {
        _mensagemErro = "Erro ao cadastrar usuário, verifique os campos";
      });
    }
  );
}

// ignore: unused_element
Future<void> _recuperarDadosUsuario() async {

  FirebaseAuth auth = FirebaseAuth.instance;
  User? usuarioLogado = auth.currentUser;

  if (usuarioLogado != null) {

    FirebaseFirestore db = FirebaseFirestore.instance;

    DocumentSnapshot snapshot = await db
        .collection("usuarios")
        .doc(usuarioLogado.uid)
        .get();

    if (snapshot.exists) {

      Map<String, dynamic> dados =
          snapshot.data() as Map<String, dynamic>;

      setState(() {
        _controllerNome.text = dados["nome"];
      });

    }
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Cadastro"),
      ),
      body: Container(
        decoration: BoxDecoration(color: Color(0xff075E54)),
        padding: EdgeInsets.all(16),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 32),
                  child: Image.asset("imagens/usuario.png", width: 200, height: 150),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 8),
                  child: TextField(
                    controller: _controllerNome,
                    autofocus: true,
                    keyboardType: TextInputType.text,
                    style: TextStyle(fontSize: 20),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(32, 16, 32, 16),
                      filled: true,
                      fillColor: Colors.white,
                      hintText: "Nome",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 8),
                  child: TextField(
                    controller: _controllerEmail,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(fontSize: 20),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(32, 16, 32, 16),
                      filled: true,
                      fillColor: Colors.white,
                      hintText: "E-mail",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                    ),
                  ),
                ),
                TextField(
                  obscureText: true,
                  controller: _controllerSenha,
                  keyboardType: TextInputType.text,
                  style: TextStyle(fontSize: 20),
                  decoration: InputDecoration(
                    contentPadding: EdgeInsets.fromLTRB(32, 16, 32, 16),
                    filled: true,
                    fillColor: Colors.white,
                    hintText: "Senha",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(top: 16, bottom: 10),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.lightGreen,
                      foregroundColor: Colors.white,
                      elevation: 9,
                      padding: EdgeInsets.fromLTRB(32, 16, 32, 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(32)),
                    ),
                    onPressed: () {
                      _validarCampos ();
                    },
                    child: Text("Cadastrar"),
                  ),
                ),
                Center(
                  child: Text(
                  _mensagemErro,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 20,
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
