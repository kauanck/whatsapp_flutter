// ignore_for_file: avoid_print, unused_element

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

    // ignore: duplicate_ignore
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
      backgroundColor: Color(0xFFF7F8FA),

      appBar: AppBar(
        title: Text(
          "Configurações",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Color(0xFF075E54),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),

        child: Column(
          children: [

            SizedBox(height: 25),

            CircleAvatar(
              radius: 75,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: _imagem != null
                  ? FileImage(_imagem!)
                  : NetworkImage("https://i.pravatar.cc/150?img=12"),

              onBackgroundImageError: (exception, stackTrace) {
                print("Erro ao carregar imagem: $exception");
              },
            ),

            SizedBox(height: 20),

            Text(
              "Sua foto de perfil",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                OutlinedButton.icon(
                  onPressed: () {
                    _recuperarImagem("camera");
                  },
                  icon: Icon(Icons.camera_alt_outlined),
                  label: Text("Câmera"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFF075E54),
                    side: BorderSide(color: Color(0xFF075E54)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                SizedBox(width: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    _recuperarImagem("galeria");
                  },
                  icon: Icon(Icons.photo_library_outlined),
                  label: Text("Galeria"),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Color(0xFF075E54),
                    side: BorderSide(color: Color(0xFF075E54)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 40),

            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Informações pessoais",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            SizedBox(height: 14),

            TextField(
              controller: _controllerNome,
              keyboardType: TextInputType.text,
              style: TextStyle(fontSize: 16),

              decoration: InputDecoration(
                labelText: "Nome",
                hintText: "Digite seu nome",
                prefixIcon: Icon(
                  Icons.person_outline,
                  color: Color(0xFF075E54),
                ),
                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Colors.grey.shade300,
                  ),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(
                    color: Color(0xFF075E54),
                    width: 1.5,
                  ),
                ),
              ),
            ),

            SizedBox(height: 25),

            SizedBox(
              width: double.infinity,
              height: 52,

              child: ElevatedButton.icon(
                onPressed: () {
                  _atualizarNomeFirestore();
                },

                icon: Icon(Icons.save_outlined),
                label: Text(
                  "Salvar alterações",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF075E54),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}