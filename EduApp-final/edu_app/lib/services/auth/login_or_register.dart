import 'package:edu_app/pages/login_page.dart';
import 'package:edu_app/pages/register_page.dart';
import 'package:flutter/material.dart';

/*

Sa ovim odlucujemo jesmo li na log in ili register pageu

 */

class LoginOrRegister extends StatefulWidget {
  const LoginOrRegister({super.key});

  @override
  State<LoginOrRegister> createState() => _LoginOrRegisterState();
}

class _LoginOrRegisterState extends State<LoginOrRegister> {
  //Prvo ce se prikazati login page

  bool showLoginPage = true;

  // mijenjanje izmedju login pagea i register pagea
  void togglePages() {
    setState(() {
      showLoginPage = !showLoginPage;
    });
  }

  //UI
  @override
  Widget build(BuildContext context) {
    if (showLoginPage) {
      return LoginPage(onTap: togglePages);
    } else {
      return RegisterPage(onTap: togglePages);
    }
  }
}
