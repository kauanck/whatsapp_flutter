import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/cadastro.dart';
import 'package:whatsapp_pjt/configuracoes.dart';
import 'package:whatsapp_pjt/home.dart';
import 'package:whatsapp_pjt/login.dart';
import 'package:whatsapp_pjt/mensagens.dart';

class RouteGenerator {

  

  static Route<dynamic> generateRoute(RouteSettings settings) {

    final args = settings.arguments;

    switch (settings.name) {
      case '/':
        return MaterialPageRoute(
          builder: (context) => Login(),
        );
        case '/login':
        return MaterialPageRoute(
          builder: (context) => Login(),
        );
        case '/cadastro':
        return MaterialPageRoute(
          builder: (context) => Cadastro(),
        );
        case '/home':
        return MaterialPageRoute(
          builder: (context) => Home(),
        );
        case '/configuracoes':
        return MaterialPageRoute(
          builder: (context) => Configuracoes(),
        );
        case '/mensagens':
        return MaterialPageRoute(
          builder: (context) => Mensagens(contato: args as dynamic),
        );
      default:
        return _erroRota();
    }
  }

  static Route<dynamic> _erroRota() {
    return MaterialPageRoute(
      builder: (_){
        return Scaffold(
          appBar: AppBar(
            title: Text("Tela não encontrada!"),
          ),
          body: Center(
            child: Text("Tela não encontrada!"),
          ),
        );
      }
    );
  }
}