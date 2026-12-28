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
      return ListView.builder(
        itemCount: ListaConversa.length,
        itemBuilder: (context, index) {
          Conversa conversa = ListaConversa[index];

          return ListTile(
            contentPadding: EdgeInsets.fromLTRB(16, 8, 16, 8),
            leading: CircleAvatar(
              maxRadius: 30,
              backgroundColor: Colors.grey,
              backgroundImage: NetworkImage(conversa.caminhoFoto),
            ),
            title: Text(
              conversa.nome,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(conversa.mensagem),
          );
        },
      );
    }
}