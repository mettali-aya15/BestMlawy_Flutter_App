import 'package:bestmlawi/global_var.dart';
import 'package:bestmlawi/pages/cart_page.dart';
import 'package:bestmlawi/pages/favorites_page.dart';
import 'package:bestmlawi/pages/home_page.dart';
import 'package:bestmlawi/pages/sign_in_page.dart';

import 'package:bestmlawi/pages/sign_up_page.dart';
import 'package:bestmlawi/pages/sign_up_second_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:bestmlawi/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});



  @override
  Widget build(BuildContext context) {

    var routes = {
      '/signin': (context) => SignInPage(),
      '/signup': (context) => SignUpPage(),
      '/signupsecond': (context) => SignUpSecondPage(),
      '/home': (context) => HomePage(),
      '/explore': (context) => HomePage(page: 1),
      '/cart': (context) => HomePage(page: 2),
    };
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          inversePrimary: textInverseColor,
          primary: brandColor,
          seedColor: Colors.deepPurpleAccent,
        ),
        textTheme: TextTheme(
          titleLarge: TextStyle(fontSize: 30.0, fontWeight: FontWeight.bold),
          bodyMedium: TextStyle(fontSize: 14.0, fontFamily: 'OpenSans', color: Colors.black54),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: brandColor,
          foregroundColor: Colors.white,
        ),
        snackBarTheme: SnackBarThemeData(
          backgroundColor: textInverseColor,
          contentTextStyle: TextStyle(
            color: brandColor,
          ),
        ),
      ),
      routes: routes,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          if (snapshot.hasData) {
            FirebaseFirestore db = FirebaseFirestore.instance;
            db.collection("users").doc(snapshot.data!.uid).get().then((value) {
              if (value.data()?['address'] == null) {
                return SignUpSecondPage();
              }
            });
            return HomePage(page: 0,);
          } else {
            return SignInPage();
          }
        },
      ),
    );
  }
}
