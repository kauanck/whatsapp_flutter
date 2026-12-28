import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/usuario.dart';

class Mensagens extends StatefulWidget {
  const Mensagens({super.key, required this.contato});

  final Usuario contato;

  @override
  State<Mensagens> createState() => _MensagensState();
}

class _MensagensState extends State<Mensagens> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.contato.nome,
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(),
    );
  }
}