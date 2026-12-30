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

  Future<List<Usuario>> _recuperarContatos() async {
    FirebaseFirestore db = FirebaseFirestore.instance;

    User? usuarioLogado = FirebaseAuth.instance.currentUser;

    if (usuarioLogado == null) return [];

    String idLogado = usuarioLogado.uid;

    QuerySnapshot querySnapshot = await db.collection("usuarios").get();

    List<Usuario> listaUsuarios = [];

    for (DocumentSnapshot item in querySnapshot.docs) {
      Map<String, dynamic> dados = item.data() as Map<String, dynamic>;

      // Ignora o próprio usuário
      if (item.id == idLogado) continue;

      // Ignora documentos incompletos ou de teste
      String email = dados["email"]?.toString() ?? "";
      String nome = dados["nome"]?.toString() ?? "";

      if (email.isEmpty || nome.isEmpty) continue;

      Usuario usuario = Usuario();
      usuario.idUsuario = item.id;
      usuario.nome = nome;
      usuario.email = email;
      usuario.imagem = dados["imagem"]?.toString() ?? "";

      listaUsuarios.add(usuario);
    }

    return listaUsuarios;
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

            if (usuarios.isEmpty) {
  return Center(
    child: Text(
      "Nenhum contato encontrado",
      style: TextStyle(
        color: Colors.grey.shade600,
        fontSize: 15,
      ),
    ),
  );
}

    return ListView.separated(
      padding: EdgeInsets.symmetric(vertical: 6),

      itemCount: usuarios.length,

      separatorBuilder: (context, index) {
        return Divider(
          height: 1,
          thickness: 0.6,
          indent: 82,
          endIndent: 16,
          color: Colors.grey.shade300,
        );
      },

      itemBuilder: (context, index) {
        Usuario usuario = usuarios[index];

        return ListTile(
          onTap: () {
            Navigator.pushNamed(
              context,
              "/mensagens",
              arguments: usuario,
            );
          },

          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),

          leading: CircleAvatar(
            radius: 26,
            backgroundColor: Color(0xFFD8F3E8),

            backgroundImage: usuario.imagem.isNotEmpty
                ? NetworkImage(usuario.imagem)
                : null,

            child: usuario.imagem.isEmpty
                ? Text(
                    usuario.nome.isNotEmpty
                        ? usuario.nome[0].toUpperCase()
                        : "?",
                    style: TextStyle(
                      color: Color(0xFF075E54),
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  )
                : null,
          ),

          title: Text(
            usuario.nome,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),

          // subtitle: Text(
          //   usuario.email,
          //   style: TextStyle(
          //     fontSize: 14,
          //     color: Colors.grey.shade600,
          //   ),
          // ),

          trailing: Icon(
            Icons.arrow_forward_ios,
            size: 16,
            color: Colors.grey.shade400,
          ),
        );
      },
    );
        }
      },
    );
  }
}
