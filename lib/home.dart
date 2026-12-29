import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/model/telas/aba_contatos.dart';
import 'package:whatsapp_pjt/model/telas/aba_conversas.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> with SingleTickerProviderStateMixin {

  late TabController _tabController;

  List<String> itensMenu = [
    "Configurações", "Deslogar"
  ];

  // ignore: unused_field
  String _emailUsuario = "";

  // ignore: strict_top_level_inference
  _recuperarDadosUsuario() async {
    FirebaseAuth auth = FirebaseAuth.instance;
    User? usuarioLogado = auth.currentUser;

    setState(() {
      _emailUsuario = usuarioLogado?.email ?? "";
    });
  }

  void _verificarUsuarioLogado() {
  FirebaseAuth auth = FirebaseAuth.instance;

  User? usuarioLogado = auth.currentUser;

  debugPrint("Verificando usuário...");
  debugPrint("Usuário: ${usuarioLogado?.email}");

  if (usuarioLogado == null && mounted) {
    debugPrint("Abrindo Home...");
    Navigator.pushReplacementNamed(context, "/login");
  }
  }

  @override
  void initState() {
    super.initState();

    _verificarUsuarioLogado();
    _recuperarDadosUsuario();

    _tabController = TabController(
      length: 2,
      vsync: this
    );
  }

  @override
    void dispose() {
      _tabController.dispose();
      super.dispose();
    }   

    // ignore: strict_top_level_inference
    _deslogarUsuario() async {

      FirebaseAuth auth = FirebaseAuth.instance;
      await auth.signOut();

          Navigator.pushReplacementNamed(context, "/login");

    }

    // ignore: strict_top_level_inference
    _escolhaMenuItem(String itemEscolhido) {

      switch(itemEscolhido) {
        case "Configurações":
            Navigator.pushNamed(context, "/configuracoes");
          break;
        case "Deslogar":
          _deslogarUsuario();
          break;
        
      }

      //print("Item escolhido:" + itemEscolhido);


    }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF7F8FA),

      appBar: AppBar(
        backgroundColor: Color(0xFF075E54),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        surfaceTintColor: Colors.transparent,

        title: Text(
          "WhatsApp",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 23,
          ),
        ),

        bottom: TabBar(
          controller: _tabController,
          indicatorWeight: 3,
          indicatorColor: Colors.white,
          indicatorSize: TabBarIndicatorSize.label,

          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,

          labelPadding: EdgeInsets.symmetric(vertical: 12),

          labelStyle: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),

          unselectedLabelStyle: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.normal,
          ),

          tabs: [
            Tab(text: "Conversas"),
            Tab(text: "Contatos"),
          ],
        ),

        actions: [
          PopupMenuButton<String>(
            onSelected: _escolhaMenuItem,
            itemBuilder: (context) {
              return itensMenu.map((String item) {
                return PopupMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList();
            },
          )
        ],
      ),

      body: TabBarView(
        controller: _tabController,
        children: [
          AbaConversas(),
          AbaContatos(),
        ],
      ),
    );
  }
}  