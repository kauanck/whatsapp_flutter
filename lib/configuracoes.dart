// ignore_for_file: unused_element

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Configuracoes extends StatefulWidget {
  const Configuracoes({super.key});

  @override
  State<Configuracoes> createState() => _ConfiguracoesState();
}

class _ConfiguracoesState extends State<Configuracoes> {

  Future<void> _recuperarImagemSalva() async {
  final preferencias = await SharedPreferences.getInstance();

  final String? caminhoImagem = preferencias.getString("caminhoImagem");

  if (caminhoImagem != null) {
    setState(() {
      _imagem = File(caminhoImagem);
    });
  }  
  }

    @override
    void initState() {
      super.initState();

      _recuperarImagemSalva();
      _recuperarDadosUsuario();
    }

  Future<void> _salvarImagemLocal(File imagem) async {
  // 1. Recupera a pasta de documentos do aplicativo
  final diretorio = await getApplicationDocumentsDirectory();

  // 2. Define o nome do arquivo
  final caminhoImagem = path.join(diretorio.path, "foto_perfil.jpg");

  // 3. Copia a imagem para a pasta do aplicativo
  final imagemSalva = await imagem.copy(caminhoImagem);

  // 4. Guarda o caminho da imagem
  final preferencias = await SharedPreferences.getInstance();

  await preferencias.setString("caminhoImagem", imagemSalva.path);
  }

  final TextEditingController _controllerNome = TextEditingController();

  File? _imagem;

  Future<void> _salvarDadosUsuario() async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString("nome", _controllerNome.text.trim());
  }

  Future<void> _recuperarImagem(String origemImagem) async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagemSelecionada;

    switch (origemImagem) {
      case "camera":
        imagemSelecionada = await picker.pickImage(source: ImageSource.camera);
        break;
      case "galeria":
        imagemSelecionada = await picker.pickImage(source: ImageSource.gallery);
        break;
      default:
        imagemSelecionada = null;
    }

    if (imagemSelecionada != null) {
      final File imagemTemporaria = File(imagemSelecionada.path);

      await _salvarImagemLocal(imagemTemporaria);

      setState(() {
        _imagem = imagemTemporaria;
      });
    }
  }   

  Future<void> _atualizarNomeFirestore() async {
  final nome = _controllerNome.text.trim();

  if (nome.isEmpty) {
    return;
  }

  FirebaseAuth auth = FirebaseAuth.instance;
  User? usuarioLogado = auth.currentUser;

  if (usuarioLogado != null) {

    FirebaseFirestore db = FirebaseFirestore.instance;

    await db.collection("usuarios")
        .doc(usuarioLogado.uid)
        .update({
          "nome": nome
        });

    await usuarioLogado.updateDisplayName(nome);

    // ignore: avoid_print
    print("Nome atualizado com sucesso!");
  }
}

  @override
  void dispose() {
    _controllerNome.dispose();
    super.dispose();
  }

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
        title: Text("Configurções"),
      ),
      body: Container(
        padding: EdgeInsets.all(32),
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 100,
                    backgroundColor: Colors.grey,
                    backgroundImage: _imagem != null
                      ? FileImage(_imagem!)
                      : NetworkImage("https://i.pravatar.cc/150?img=12"),
                    onBackgroundImageError: (exception, stackTrace) {
                      // ignore: avoid_print
                      print("Erro ao carregar imagem: $exception");
                    },
                  ),
                  Padding(
                    padding: EdgeInsetsGeometry.only(top: 12)
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton(
                        child: Text("Câmera", style: TextStyle(color: Colors.black),),
                        onPressed: () {
                          _recuperarImagem("camera");
                        },
                      ),
                      Padding(
                        padding: EdgeInsetsGeometry.all(16)
                      ),
                      OutlinedButton(
                        child: Text("Galeria", style: TextStyle(color: Colors.black),),
                        onPressed: () {
                          _recuperarImagem("galeria");
                        },
                      ),
                    ],
                  ),
                  Padding(
                  padding: EdgeInsetsGeometry.only(bottom: 0, top: 15),
                  child: TextField(
                    controller: _controllerNome,
                    autofocus: true,
                    keyboardType: TextInputType.text,
                    style: TextStyle(fontSize: 20),
                    // onChanged: (texto){
                    //   _atualizarNomeFirestore(texto);
                    // },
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
                      _atualizarNomeFirestore();
                    },
                    child: Text("Salvar"),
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