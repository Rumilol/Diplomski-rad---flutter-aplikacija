import 'package:edu_app/pages/home_page.dart';
import 'package:edu_app/services/auth/login_or_register.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

/*
Auth gate file sluzi za provjeru ako je korisnik loginan ili ne
kako bi sprjecili ponovno loginanje u aplikaciju prilikom svakog otvaranja


ako je user loginan prelazimo na home page

ako nije onda idemo na login/register page
*/

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          //ako je user loginan
          if (snapshot.hasData) {
            return const HomePage();
          }
          //ako user nije loginan
          else {
            return const LoginOrRegister();
          }
        },
      ),
    );
  }
}
