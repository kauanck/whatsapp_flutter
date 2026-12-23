import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/conversa.dart';

class AbaContatos extends StatefulWidget {
  const AbaContatos({super.key});

  @override
  State<AbaContatos> createState() => _AbaContatosState();
}

class _AbaContatosState extends State<AbaContatos> {

  List<Conversa> ListaContatos = [
    Conversa(
      "Kauan Karpovicz",
      "",
      "https://i.pravatar.cc/150?img=12"
    ),
    Conversa(
      "Maria",
      "",
      "https://i.pravatar.cc/150?img=5"
    ),
    Conversa(
      "João",
      "",
      "https://i.pravatar.cc/150?img=8"
    ),
    Conversa(
      "Pedro",
      "",
      "https://i.pravatar.cc/150?img=11"
    ),
    Conversa(
      "Ana",
      "",
      "https://i.pravatar.cc/150?img=24"
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: ListaContatos.length,
      itemBuilder: (context, index) {

        Conversa contato = ListaContatos[index];

        return ListTile(
          contentPadding: EdgeInsets.fromLTRB(16, 8, 16, 8),

          leading: CircleAvatar(
            radius: 30,
            backgroundColor: Colors.grey,
            backgroundImage: NetworkImage(contato.caminhoFoto),
          ),

          title: Text(contato.nome),
        );
      },
    );
  }
}