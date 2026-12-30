// ignore_for_file: avoid_print, strict_top_level_inference
import 'dart:io';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/mensagem.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:whatsapp_pjt/model/usuario.dart';

class CaixaMensagem extends StatefulWidget {
  const CaixaMensagem({super.key, required this.contato});

  final Usuario contato;

  @override
  State<CaixaMensagem> createState() => _CaixaMensagemState();
}

class _CaixaMensagemState extends State<CaixaMensagem> {

  String _idUsuarioLogado = "";
  String _idUsuarioDestinatario = "";
  // ignore: prefer_final_fields
  TextEditingController _controllerMensagem = TextEditingController();


  Future<void>_enviarMensagem() async {

    String textoMensagem = _controllerMensagem.text;
    if(textoMensagem.isNotEmpty){

      Mensagem mensagem = Mensagem();
      mensagem.idUsuario = _idUsuarioLogado;
      mensagem.textoMensagem = textoMensagem;
      mensagem.urlImagem = "";
      mensagem.tipo = "texto";

      await _salvarMensagem(
        _idUsuarioLogado, 
        _idUsuarioDestinatario, mensagem
        );

      await _salvarMensagem(
        _idUsuarioDestinatario, 
        _idUsuarioLogado, 
        mensagem
        );

      await _atualizarConversa(
        _idUsuarioLogado,
        _idUsuarioDestinatario,
        mensagem,
      );

      await _atualizarConversa(
        _idUsuarioDestinatario,
        _idUsuarioLogado,
        mensagem
      );
    }
}

  _salvarMensagem(String idRemetente, String idDestinatario, Mensagem msg) async {
    FirebaseFirestore db = FirebaseFirestore.instance;

    await db.collection("mensagens")
        .doc(idRemetente)
        .collection(idDestinatario)
        .add({
          ...msg.toMap(),
          "data": FieldValue.serverTimestamp(),
        });

    _controllerMensagem.clear();
  }

Future<void> _atualizarConversa(
  String idUsuario,
  String idContato,
  Mensagem mensagem,
) async {
  FirebaseFirestore db = FirebaseFirestore.instance;

  await db
  .collection("conversas")
  .doc(idUsuario)
  .collection("contatos")
  .doc(idContato)
  .set({
    "idContato": idContato,
    "ultimaMensagem": mensagem.tipo == "imagem"
      ? "📷 Imagem"
      : mensagem.textoMensagem,
    "tipo": mensagem.tipo,
    "data": FieldValue.serverTimestamp(),
  });
}

Future<void> _enviarFoto() async {
  showModalBottomSheet(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: Icon(
                Icons.photo_library,
                color: Color(0xff075E54),
              ),
              title: Text("Escolher da galeria"),
              onTap: () {
                Navigator.pop(context);
                _selecionarImagem(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: Icon(
                  Icons.camera_alt,
                  color: Color(0xff075E54),
                ),
                title: Text("Tirar uma foto"),
                onTap: () {
                  Navigator.pop(context);
                  _selecionarImagem(ImageSource.camera);
              },
            ),
          ],
        ),
      );
    },
  );
}

Future<void> _selecionarImagem(ImageSource origem) async {
  try {
    final ImagePicker picker = ImagePicker();

    final XFile? imagemSelecionada = await picker.pickImage(
      source: origem,
    );

    if ( imagemSelecionada != null) {
      File imagem = File(imagemSelecionada.path);

      await _enviarImagemCloudnary(imagem);
    }
  } catch (erro) {
    print("Erro ao selecionar imagem: $erro");
  }
}

Future<void> _enviarImagemCloudnary(File imagem) async {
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

      String imagemUrl = dados["secure_url"];

      Mensagem mensagem = Mensagem();

      mensagem.idUsuario = _idUsuarioLogado;
      mensagem.textoMensagem = "";
      mensagem.urlImagem = imagemUrl;
      mensagem.tipo = "imagem";

      await _salvarMensagem(
        _idUsuarioLogado,
        _idUsuarioDestinatario,
        mensagem,
      );

      await _salvarMensagem(
        _idUsuarioDestinatario,
        _idUsuarioLogado,
        mensagem,
      );

      await _atualizarConversa(
        _idUsuarioLogado,
        _idUsuarioDestinatario,
        mensagem,
      );

      await _atualizarConversa(
        _idUsuarioDestinatario,
        _idUsuarioLogado,
        mensagem,
      );

      print("Imagem enviada com sucesso!");
    } else {
      print("Erro no Cloudnary: $respostaBody");
    }
  } catch (erro) {
    print("Erro no upload: $erro");
  }
}

Future<void> _recuperarDadosUsuario() async {
  FirebaseAuth auth = FirebaseAuth.instance;
  User? usuarioLogado = auth.currentUser;

  if (usuarioLogado != null) {
    _idUsuarioLogado = usuarioLogado.uid;
    _idUsuarioDestinatario = widget.contato.idUsuario;
  }
}

@override
  void initState() {
    super.initState();
    _recuperarDadosUsuario();
  }


  
  @override
    Widget build(BuildContext context) {
      return Container(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _controllerMensagem,
                autofocus: true,
                keyboardType: TextInputType.multiline,
                minLines: 1,
                maxLines: 5,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  hintText: "Digite uma mensagem...",
                  hintStyle: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 15,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  prefixIcon: Icon(
                    Icons.emoji_emotions_outlined,
                    color: Colors.grey.shade600,
                  ),
                  suffixIcon: IconButton(
                    onPressed: _enviarFoto,
                    icon: Icon(
                      Icons.attach_file,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide(
                      color: Color(0xff075E54),
                      width: 1,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(width: 8),

            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: Color(0xff075E54),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: _enviarMensagem,
                icon: Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
