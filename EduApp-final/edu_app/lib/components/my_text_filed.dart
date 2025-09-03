import 'package:flutter/material.dart';
/*
TEXT FIELD

Box za usere da mogu utipkavati 

Trebam

Text controller
Hint text kao ''unesi sifru''
obscure text -> ako je TRUE onda ce sakriti sifru prilikom upisivanja




 */

class MyTextFiled extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool obscureText;

  const MyTextFiled({
    super.key,
    required this.controller,
    required this.hintText,
    required this.obscureText,
  });

  // UI za text field

  //ekapsuliranje naseg koda je korisno kada zelimo drugaciji text filed za razlicite komponente
  @override
  Widget build(BuildContext context) {
    return TextField(
      //controller
      controller: controller,
      obscureText: obscureText,
      decoration: InputDecoration(
        //border unselected
        enabledBorder: OutlineInputBorder(
          //uredjivanje border
          borderSide: BorderSide(color: Theme.of(context).colorScheme.tertiary),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          //uredjivanje border
          borderSide: BorderSide(color: Theme.of(context).colorScheme.primary),
          borderRadius: BorderRadius.circular(12),
        ),
        fillColor: Theme.of(context).colorScheme.secondary,
        filled: true,
        hintText: hintText,
        hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}
