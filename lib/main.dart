
import 'package:material_ui/material_ui.dart';
import 'package:whatsapp_pjt/login.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:whatsapp_pjt/route_generator.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MaterialApp(
      home: Login(),
        theme: ThemeData(
          primaryColor: Color(0xff075E54),

          appBarTheme: AppBarTheme(
            backgroundColor: Color(0xff075E54),
            foregroundColor: Colors.white,
            elevation: 6,
            shadowColor: Colors.black,
            surfaceTintColor: Colors.transparent,
          ),
        ),
        initialRoute: "/",
        onGenerateRoute: RouteGenerator.generateRoute,
      debugShowCheckedModeBanner: false,
    ),
  );
}
