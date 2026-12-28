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

  @override
  void initState() {
    super.initState();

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
      appBar: AppBar(
        title: Text(
          "WhatsApp",
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorWeight: 4,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white,
          labelPadding: EdgeInsets.symmetric(vertical: 12),
          labelStyle: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 18,
            color: Colors.white,
          ),
          tabs: [
            Tab(text: "Conversas"),
            Tab(text: "Contatos"),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            onSelected: _escolhaMenuItem,
            itemBuilder: (context){
              return itensMenu.map((String item){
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