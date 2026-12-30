// ignore_for_file: avoid_print, unused_element

import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class Configuracoes extends StatefulWidget {
  const Configuracoes({super.key});

  @override
  State<Configuracoes> createState() => _ConfiguracoesState();
}

class _ConfiguracoesState extends State<Configuracoes> {

  @override
  void initState() {
    super.initState();
    _recuperarDadosUsuario();
  }

  final TextEditingController _controllerNome = TextEditingController();   
  String? _urlImagem;
  bool _enviandoImagem = false;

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


Future<void> _enviarImagemCloudinary(File imagem) async {
  setState(() {
    _enviandoImagem = true;
  });

  try {
    final url = Uri.parse(
      "https://api.cloudinary.com/v1_1/nbzibb6t/image/upload",
    );

    final requisicao = http.MultipartRequest("POST", url);

    requisicao.fields["upload_preset"] = "whatsapp_perfil";

    requisicao.files.add(
      await http.MultipartFile.fromPath("file", imagem.path),
    );

    final resposta = await requisicao.send();

    final respostaBody = await resposta.stream.bytesToString();

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(respostaBody);

      final String imagemUrl = dados["secure_url"];

      User? usuarioLogado = FirebaseAuth.instance.currentUser;

      if (usuarioLogado != null) {
        await FirebaseFirestore.instance
            .collection("usuarios")
            .doc(usuarioLogado.uid)
            .update({
              "imagem": imagemUrl,
            });
      }

      if (!mounted) return;

      setState(() {
        _urlImagem = imagemUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Foto atualizada com sucesso!")),
      );
    } else {
      throw Exception("Erro no upload: ${resposta.statusCode}");
    }
  } catch (erro) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erro ao enviar imagem: $erro")),
    );
  } finally {
    if (mounted) {
      setState(() {
        _enviandoImagem = false;
      });
    }
  }
}

Future<void> _recuperarImagem(String origemImagem) async {
  final ImagePicker picker = ImagePicker();

  final XFile? imagemSelecionada;

  switch (origemImagem) {
    case "camera":
      imagemSelecionada = await picker.pickImage(
        source: ImageSource.camera,
      );
      break;

    case "galeria":
      imagemSelecionada = await picker.pickImage(
        source: ImageSource.gallery,
      );
      break;

    default:
      imagemSelecionada = null;
  }

  if (imagemSelecionada != null) {
    final File imagem = File(imagemSelecionada.path);

    await _enviarImagemCloudinary(imagem);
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
        _controllerNome.text = dados["nome"] ?? "";
        _urlImagem = dados["imagem"];
      });
      print("URL DA FOTO NO FIRESTORE: $_urlImagem");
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
              backgroundImage: _urlImagem != null && _urlImagem!.isNotEmpty
              ? NetworkImage(_urlImagem!)
              : null,

              child: _urlImagem == null || _urlImagem!.isEmpty
              ? Icon(
                  Icons.person,
                  size: 75,
                  color: Color(0xff075E54),
                )
              : null,
            ),
            if (_enviandoImagem) ...[
              SizedBox(height: 12),
              CircularProgressIndicator(
                color: Color(0xff075E54),
              ),
              SizedBox(height: 8),
              Text("Enviando foto..."),
            ],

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
                  onPressed: _enviandoImagem
                    ? null
                    : () {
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
                  onPressed: _enviandoImagem
                    ? null
                    : () {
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