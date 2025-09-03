import 'package:flutter/material.dart';

/*
button za koristenje 

Potreban je text i funkcija(on tap)
 */

class MyButton extends StatelessWidget {
  final String text;
  final void Function()? onTap;

  const MyButton({super.key, required this.text, required this.onTap});

  //UI butona
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        //uredjivanje butona
        padding: const EdgeInsets.all(25),

        decoration: BoxDecoration(
          //boja
          color: Theme.of(context).colorScheme.secondary,

          borderRadius: BorderRadius.circular(12),
        ),

        //dekoracije teksta
        child: Center(
          child: Text(
            text,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),
    );
  }
}
