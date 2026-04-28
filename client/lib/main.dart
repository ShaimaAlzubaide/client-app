import 'package:client/firebase_options.dart';
import 'package:client/screens/client_login.dart';
import 'package:client/screens/clientdashboard.dart';
import 'package:client/screens/firstpages.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAppCheck.instance.activate(
    androidProvider: AndroidProvider.playIntegrity,
    webProvider: ReCaptchaV3Provider('your-site-key'), 
  );

  runApp(ClientApp());
}

class ClientApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    

    return MaterialApp(

      title: 'تطبيق المندوب',
      routes: {
    
        '/clientdashboard': (context) => ClientDashboard(),
        '/login':(context)=>LoginPage()
       
      },
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Amiri',
      ),
      home: Firstpages()
    );
  }
}
