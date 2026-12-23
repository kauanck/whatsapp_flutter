import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/cadastro.dart';
import 'package:whatsapp_pjt/home.dart';
import 'package:whatsapp_pjt/model/usuario.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {

  TextEditingController _controllerEmail = TextEditingController();
  TextEditingController _controllerSenha = TextEditingController();
  String _mensagemErro = "";

  void _validarCampos() {
  String email = _controllerEmail.text;
  String senha = _controllerSenha.text;

  if (email.isNotEmpty && email.contains("@")) {

      if (senha.isNotEmpty) {

        setState(() {
          _mensagemErro = "";
        });

        Usuario usuario = Usuario("", email, senha);

        _logarUsuario(usuario);

      } else {
        setState(() {
          _mensagemErro = "Preencha a senha!";
        });
      }

    } else {
      setState(() {
        _mensagemErro = "Preencha o E-mail utilizando @";
      });
    }
}

_logarUsuario(Usuario usuario) {

  FirebaseAuth auth = FirebaseAuth.instance;

  auth.signInWithEmailAndPassword(
    email: usuario.email.trim(),
    password: usuario.senha,
  ).then((firebaseUser) {

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Home(),
      ),
    );

  }).catchError((error) {

    setState(() {
      _mensagemErro = "Erro ao autenticar usuário, verifique e-mail e senha";
    });

  });
}

void _verificarUsuarioLogado() {
  FirebaseAuth auth = FirebaseAuth.instance;

  User? usuarioLogado = auth.currentUser;

  debugPrint("Verificando usuário...");
  debugPrint("Usuário: ${usuarioLogado?.email}");

  if (usuarioLogado != null && mounted) {
    debugPrint("Abrindo Home...");

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Home(),
      ),
    );
  }
}

@override
void initState() {
  super.initState();

  WidgetsBinding.instance.addPostFrameCallback((_) {
    _verificarUsuarioLogado();
  });
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                  child: Image.asset(
                    "imagens/logo.png", 
                    width: 200, 
                    height: 150,
                    ),
                ),
                Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 8),
                  child: TextField(
                    controller: _controllerEmail,
                    autofocus: true,
                    keyboardType: TextInputType.emailAddress,
                    style: TextStyle(fontSize: 20),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(32, 16, 32, 16),
                      filled: true,
                      fillColor: Colors.white,
                      hintText: "E-mail",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Color(0xff075E54),
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Color(0xff075E54),
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Color(0xff075E54),
                          width: 2,
                        ),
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
                        borderSide: BorderSide(
                          color: Color(0xff075E54),
                          width: 2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Color(0xff075E54),
                          width: 2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: Color(0xff075E54),
                          width: 2,
                        ),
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
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(32),
                      )
                      ),
                    onPressed: () {
                      _validarCampos();
                      },
                    child: Text("Entrar"),
                  )
                ),
                Center(
                  child: GestureDetector(
                    child: Text(
                      "Não tem conta? Cadastre-se!",
                      style: TextStyle(
                        color: Colors.white
                      ),
                    ),
                    onTap: () {
                      Navigator.push(
                        context, 
                        MaterialPageRoute(
                          builder: (context) => Cadastro()
                        )
                      );
                    },
                  ),
                ),
                Padding(padding: EdgeInsetsGeometry.only(top: 16)),
                Center(
                  child: Text(
                  _mensagemErro,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}