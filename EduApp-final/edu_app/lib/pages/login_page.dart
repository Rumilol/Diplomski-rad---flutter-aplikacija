import 'package:edu_app/components/my_button.dart';
import 'package:edu_app/components/my_loading_circle.dart';
import 'package:edu_app/components/my_text_filed.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:flutter/material.dart';

/*
LogIN PAGE

User se moze logirati sa svojim emailom i sifrom




Kad se korisnik uspjesno logira prebacit ce se na  home page



Ako nema racuna moze ga kreirati pomocu register pagea
 */

class LoginPage extends StatefulWidget {
  final void Function()? onTap;
  const LoginPage({super.key, required this.onTap});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  //access auth service
  final _auth = AuthService();

  //text controlleri
  final TextEditingController emailController = TextEditingController();
  final TextEditingController pwController = TextEditingController();

  //login method
  void login() async {
    //Log in circle
    showLoadingCircle(context);

    //login pokusaj
    try {
      await _auth.loginEmailPassword(emailController.text, pwController.text);

      //nakon logiranja prestani loadat
      if (mounted) hideLoadingCircle(context);
    }
    //dohvati greske
    catch (e) {
      if (mounted) hideLoadingCircle(context);
      // pokazi gresku korisniku
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(title: Text(e.toString())),
        );
      }
    }
  }

  //Kreiramo UI
  @override
  Widget build(BuildContext context) {
    //scaffold
    return Scaffold(
      //pozadina boja
      backgroundColor: Theme.of(context).colorScheme.surface,

      //body
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo
                Icon(
                  Icons.lock_open_rounded,
                  size: 60,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 40),

                //Dobrodosli
                Text(
                  "Welcome back!",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 40),

                //mail tekst
                MyTextFiled(
                  controller: emailController,
                  hintText: "Enter your E-mail",
                  obscureText: false,
                ),

                const SizedBox(height: 5),

                //sifra tekst
                MyTextFiled(
                  controller: pwController,
                  hintText: "Enter your password",
                  obscureText: true,
                ),

                const SizedBox(height: 5),

                /*
                //zaboravljena sifra
                Align(
                  alignment: Alignment.center,
                  child: Text(
                    "Forgot password",
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              */
                const SizedBox(height: 30),

                //prijava botun
                MyButton(text: "Login", onTap: login),

                //sign up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Register now",
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 50),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
