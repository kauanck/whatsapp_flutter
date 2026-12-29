// ignore_for_file: strict_top_level_inference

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


  _enviarMensagem(){

    String textoMensagem = _controllerMensagem.text;
    if(textoMensagem.isNotEmpty){

      Mensagem mensagem = Mensagem();
      mensagem.idUsuario = _idUsuarioLogado;
      mensagem.textoMensagem = textoMensagem;
      mensagem.urlImagem = "";
      mensagem.tipo = "texto";

      _salvarMensagem(_idUsuarioLogado, _idUsuarioDestinatario, mensagem);

      _salvarMensagem(_idUsuarioDestinatario, _idUsuarioLogado, mensagem);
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

_enviarFoto(){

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
    padding: EdgeInsets.all(8),
    child: Row(
      children: [
        Expanded(
          child: Padding(
            padding: EdgeInsetsGeometry.only(right: 8),
            child: TextField(
                    controller: _controllerMensagem,
                    autofocus: true,
                    keyboardType: TextInputType.text,
                    style: TextStyle(fontSize: 20),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.fromLTRB(32, 8, 32, 8),
                      filled: true,
                      fillColor: Colors.white,
                      hintText: "Digite uma mensagem...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(32),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(32),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(32),
                        borderSide: BorderSide(color: Color(0xff075E54), width: 2),
                      ),
                      prefixIcon: IconButton(
                        onPressed: _enviarFoto,
                        icon: Icon(Icons.camera_alt),
                      )
                    ),
                  ),
          )
        ),
        ElevatedButton(
          // ignore: sort_child_properties_last
          child: Icon(Icons.send, color: Colors.white,),
          onPressed: _enviarMensagem,
          style: ElevatedButton.styleFrom(
            backgroundColor: Color(0xff075E54),
          ),
        )
      ],
    ),
  );
  }
}