// ignore_for_file: dead_code

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/caixa_mensagem.dart';
import 'package:whatsapp_pjt/model/usuario.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Mensagens extends StatefulWidget {
  const Mensagens({super.key, required this.contato});

  final Usuario contato;

  @override
  State<Mensagens> createState() => _MensagensState();
}

class _MensagensState extends State<Mensagens> {

  FirebaseFirestore db = FirebaseFirestore.instance;
  String _idUsuarioLogado = "";
  String _idUsuarioDestinatario = "";

  List<String> listaMensagens = [
    "Eai bro, tudo na paz?",
    "Sussi meu mano e tu?",
    "Na paz tb",
    "Oq anda fazendo de bom?",
    "A to na mesma! Na correria de sempre, e vc?",
    "To indo, pro Japão mês quem, bora?",
    "Bora!!",
    "Vi uns eventos top por la",
    "Po era meu sonho ir pro Japão, ver os carros de la",
    "O meu tb, vi um evento de carros daora pra gente ir",
    "Insano!! Ja to ansioso"
  ];

  @override
    void initState() {
      super.initState();

      User? usuarioLogado = FirebaseAuth.instance.currentUser;

      if (usuarioLogado != null) {
        _idUsuarioLogado = usuarioLogado.uid;
        _idUsuarioDestinatario = widget.contato.idUsuario;
      }
    }

  @override
  Widget build(BuildContext context) {

    if (_idUsuarioLogado.isEmpty || _idUsuarioDestinatario.isEmpty) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }


    var stream = StreamBuilder<QuerySnapshot>(
      stream: db.collection("mensagens")
        .doc(_idUsuarioLogado)
        .collection(_idUsuarioDestinatario)
        .orderBy("data", descending: false)
        .snapshots(),
      builder: (context, snapshot) {
        switch(snapshot.connectionState){
          case ConnectionState.none:
          case ConnectionState.waiting:
            return Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Carregando mensagens"),
                    SizedBox(height: 8),
                    CircularProgressIndicator(),
                  ],
                ),
              ),
            );
            break;
          case ConnectionState.active:
          case ConnectionState.done:
            QuerySnapshot querySnapshot = snapshot.data!;

            if(snapshot.hasError){

              return Expanded(
                child: Text("Erro ao carregar os dados!"), 
              );

            } else {
              
              return Expanded(
                child: ListView.builder(
                  itemCount: querySnapshot.docs.length,
                  itemBuilder: (context, index) {

                    List<DocumentSnapshot> mensagens = querySnapshot.docs.toList();
                    DocumentSnapshot item = mensagens[index];

                    Timestamp? data = item["data"] as Timestamp?;
                      String horario = "";

                      if (data != null) {
                        DateTime dataMensagem = data.toDate();

                        horario =
                            "${dataMensagem.hour.toString().padLeft(2, '0')}:"
                            "${dataMensagem.minute.toString().padLeft(2, '0')}";
                      }

                    double larguraContainer = MediaQuery.of(context).size.width * 0.8;


                    Alignment alinhamento = Alignment.centerRight;
                    Color cor = Color(0xffd2ffa5);
                    if(_idUsuarioLogado != item["idUsuario"]){
                      alinhamento = Alignment.centerLeft;
                      cor = Colors.white;
                    }

                      return Align(
                        alignment: alinhamento,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Container(
                            constraints: BoxConstraints(
                              maxWidth: MediaQuery.of(context).size.width * 0.8,
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: cor,
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(16),
                                topRight: Radius.circular(16),
                                bottomLeft: Radius.circular(
                                  alinhamento == Alignment.centerLeft ? 4 : 16,
                                ),
                                bottomRight: Radius.circular(
                                  alinhamento == Alignment.centerRight ? 4 : 16,
                                ),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 3,
                                  offset: Offset(0, 1),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    item["mensagem"],
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Color(0xff222222),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  horario,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                  },
                ),
              );
            }
            break;
        }
      },
    );

    // ignore: unused_local_variable
    var listView = Expanded(
      child: ListView.builder(
        itemCount: listaMensagens.length,
        itemBuilder: (context, index) {

          double larguraContainer = MediaQuery.of(context).size.width * 0.8;


          Alignment alinhamento = Alignment.centerRight;
          Color cor = Color(0xffd2ffa5);
          if(index % 2 == 0){
            alinhamento = Alignment.centerLeft;
            cor = Colors.white;
          }

          return Align(
            alignment: alinhamento,
            child: Padding(
              padding: EdgeInsetsGeometry.all(5),
              child: Container(
                width: larguraContainer,
                padding: EdgeInsetsGeometry.all(12),
                decoration: BoxDecoration(
                  color: cor,
                  borderRadius: BorderRadius.all(Radius.circular(8))
                ),
                child: Text(
                  listaMensagens[index],
                  style: TextStyle(
                    fontSize: 18,
                  ),
                ),
              ),
              ),
          );
        },
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFFD8F3E8),
              backgroundImage: widget.contato.imagem.isNotEmpty
                  ? NetworkImage(widget.contato.imagem)
                  : null,
              child: widget.contato.imagem.isEmpty
                  ? Icon(
                      Icons.person,
                      color: Color(0xff075E54),
                    )
                  : null,
            ),
            Padding(
              padding: EdgeInsetsGeometry.only(left: 6),
              child: Text(widget.contato.nome, style: TextStyle(fontWeight: FontWeight.bold),),
            )
          ],
        ),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage("imagens/bg.png"),
            fit: BoxFit.cover
          ),
        ),
        child: SafeArea(
          child: Container(
            padding: EdgeInsets.all(8),
            child: Column(
            children: [
              stream,
              CaixaMensagem(contato: widget.contato),
            ],
          ),
          )
        ),
      )
    );
  }
}