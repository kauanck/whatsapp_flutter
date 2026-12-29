import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/conversa.dart';

class AbaConversas extends StatefulWidget {
  const AbaConversas({super.key});

  @override
  State<AbaConversas> createState() => _AbaConversasState();
}

class _AbaConversasState extends State<AbaConversas> {

  // ignore: non_constant_identifier_names
  List<Conversa> ListaConversa = [
  Conversa(
    "Victor",
    "Olá, tudo bem?",
    "https://i.pravatar.cc/150?img=12"
  ),
  Conversa(
    "Maria",
    "Bom dia!",
    "https://i.pravatar.cc/150?img=5"
  ),
  Conversa(
    "João",
    "Tudo certo?",
    "https://i.pravatar.cc/150?img=8"
  ),
  Conversa(
    "Pedro",
    "Vamos conversar?",
    "https://i.pravatar.cc/150?img=11"
  ),
  Conversa(
    "Ana",
    "Até mais!",
    "https://i.pravatar.cc/150?img=24"
  ),
];

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: ListaConversa.length,

      padding: EdgeInsets.symmetric(vertical: 6),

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
        Conversa conversa = ListaConversa[index];

        return ListTile(
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 5,
          ),

          leading: CircleAvatar(
            radius: 26,
            backgroundColor: Colors.grey.shade200,
            backgroundImage: NetworkImage(conversa.caminhoFoto),
          ),

          title: Text(
            conversa.nome,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF222222),
            ),
          ),

          subtitle: Text(
            conversa.mensagem,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        );
      },
    );
  }
}