import 'package:edu_app/components/my_button.dart';
import 'package:edu_app/components/my_loading_circle.dart';
import 'package:edu_app/components/my_text_filed.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:edu_app/services/database/database_service.dart';
import 'package:flutter/material.dart';

/**
 Register page

  Korisnik unosi
  ime
  email
  sifru
 ---odabir prof/student

  kada kreira account prebacuje ga na home page

  takodjer se moze vracati natrag na log in page ako ima account
 */

class RegisterPage extends StatefulWidget {
  final void Function()? onTap;

  const RegisterPage({super.key, required this.onTap});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  //autentifikacijski servis i servis baze podataka
  final _auth = AuthService();
  final _db = DatabaseService();

  // Role selection variable
  String _selectedRole = 'student'; // Default to student

  //text controlleri
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController pwController = TextEditingController();
  final TextEditingController confirmPwController = TextEditingController();

  //botun za registriranje
  void register() async {
    //passwords match
    if (pwController.text == confirmPwController.text) {
      showLoadingCircle(context);

      //pokusaj registriranja
      try {
        //pokusaj registriranja
        await _auth.registerEmailPassword(
          emailController.text,
          pwController.text,
        );

        //kraj loadanja
        if (mounted) hideLoadingCircle(context);

        //nakon registracije spremi podatke usera tj profil u bazi podataka
        await _db.saveUserInfoInFirebase(
          name: nameController.text,
          email: emailController.text,
          role: _selectedRole, // Pass the selected role
        );
      }
      //dohvati gresku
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
    //passwords dont match = error
    else {
      showDialog(
        context: context,
        builder: (context) =>
            const AlertDialog(title: Text("Passwords dont match!")),
      );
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
                  "Create an account!",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 40),

                //ime tekst
                MyTextFiled(
                  controller: nameController,
                  hintText: "Enter name",
                  obscureText: false,
                ),

                const SizedBox(height: 5),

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

                //potvrda sifre tekst
                MyTextFiled(
                  controller: confirmPwController,
                  hintText: "Confirm your password",
                  obscureText: true,
                ),

                const SizedBox(height: 20),

                // Role Selection Section
                Text(
                  "Choose your role:",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 10),

                // Role Selection - Student
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  child: RadioListTile<String>(
                    title: const Text('Student'),
                    value: 'student',
                    groupValue: _selectedRole,
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value!;
                      });
                    },
                    activeColor: Theme.of(context).colorScheme.primary,
                  ),
                ),

                // Role Selection - Teacher
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 25),
                  child: RadioListTile<String>(
                    title: const Text('Professor'),
                    value: 'professor',
                    groupValue: _selectedRole,
                    onChanged: (value) {
                      setState(() {
                        _selectedRole = value!;
                      });
                    },
                    activeColor: Theme.of(context).colorScheme.primary,
                  ),
                ),

                const SizedBox(height: 20),

                //prijava botun
                MyButton(text: "Register", onTap: register),

                const SizedBox(height: 25),

                //Ako si vec clan log in na link
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GestureDetector(
                      onTap: widget.onTap,
                      child: Text(
                        "Already a member? Log in here!",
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
