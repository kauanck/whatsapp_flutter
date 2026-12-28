import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/usuario.dart';

class AbaContatos extends StatefulWidget {
  const AbaContatos({super.key});

  @override
  State<AbaContatos> createState() => _AbaContatosState();
}

class _AbaContatosState extends State<AbaContatos> {

  // ignore: unused_field
  String _idUsuarioLogado = "";
  String _emailUsuarioLogado = "";

  Future<List<Usuario>> _recuperarContatos() async {
    FirebaseFirestore db = FirebaseFirestore.instance;

    QuerySnapshot querySnapshot = await db.collection("usuarios").get();

    List<Usuario> listaUsuarios = [];

    for (DocumentSnapshot item in querySnapshot.docs) {
      Map<String, dynamic> dados = item.data() as Map<String, dynamic>;
      if (dados["email"] == _emailUsuarioLogado) continue;

      Usuario usuario = Usuario();
      usuario.nome = dados["nome"]?.toString() ?? "";
      usuario.email = dados["email"]?.toString() ?? "";

      listaUsuarios.add(usuario);
    }

    return listaUsuarios;
  }

  Future<void> _recuperarDadosUsuario() async {
    FirebaseAuth auth = FirebaseAuth.instance;

    User? usuarioLogado = auth.currentUser;

    _idUsuarioLogado = usuarioLogado?.uid ?? "";
    _emailUsuarioLogado = usuarioLogado?.email ?? "";
  }

  @override
  void initState() {
    super.initState();
    _recuperarDadosUsuario();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Usuario>>(
      future: _recuperarContatos(),
      builder: (context, snapshot) {
        switch (snapshot.connectionState) {
          case ConnectionState.none:
          case ConnectionState.waiting:
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Carregando contatos"),
                  SizedBox(height: 8),
                  CircularProgressIndicator(),
                ],
              ),
            );
          case ConnectionState.active:
          case ConnectionState.done:
            if (snapshot.hasError) {
              return const Center(child: Text("Erro ao carregar contatos"));
            }

            final usuarios = snapshot.data ?? <Usuario>[];

            return ListView.builder(
              itemCount: usuarios.length,
              itemBuilder: (_, index) {
                Usuario usuario = usuarios[index];

                return ListTile(
                  onTap: () {
                    Navigator.pushNamed(
                      context, 
                      "/mensagens",
                      arguments: usuario
                    );
                  },
                  contentPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  leading: CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.grey,
                    child: Text(
                      usuario.nome.isNotEmpty ? usuario.nome[0].toUpperCase() : "?",
                    ),
                  ),
                  title: Text(usuario.nome),
                );
              },
            );
        }
      },
    );
  }
}
