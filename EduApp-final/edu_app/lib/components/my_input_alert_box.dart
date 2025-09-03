import 'package:flutter/material.dart';

/*

INPUT ALRT BOX

Sluzi kao textfield gdje korisnici mogu upisivati, ovo se koristi za upisivanje bioa i pisanje nove poruke

---------------------------
za widget mi treba

text controller (user type)
hint text ('empty bio....')
funkcija 
text za tipku


*/
class MyInputAlertBox extends StatelessWidget {
  final TextEditingController textController;
  final String hintText;
  final void Function()? onPressed;
  final String onPressedText;

  const MyInputAlertBox({
    super.key,
    required this.textController,
    required this.hintText,
    required this.onPressed,
    required this.onPressedText,
  });

  //ui build
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      //curve corners
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
      ),

      //color
      backgroundColor: Theme.of(context).colorScheme.surface,

      //TEXTFIELD
      content: TextField(
        controller: textController,
        maxLength: 100,
        maxLines: 3,

        decoration: InputDecoration(
          //kad nije selectan boarder
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.tertiary,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          //border kad je selectan
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
              color: Theme.of(context).colorScheme.tertiary,
            ),
            borderRadius: BorderRadius.circular(12),
          ),

          //HINT TEXT
          hintText: hintText,
          hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),

          //textfiled color
          fillColor: Theme.of(context).colorScheme.secondary,
          filled: true,

          //counter style
          counterStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
      ),

      //BUTTONS
      actions: [
        //CANCEL tipka
        TextButton(
          onPressed: () {
            //close box
            Navigator.pop(context);

            //clear controller
            textController.clear();
          },
          child: const Text("Cancel"),
        ),

        //yes
        TextButton(
          onPressed: () {
            //close box
            Navigator.pop(context);

            //funkcija
            onPressed!();

            //clear controller
            textController.clear();
          },
          child: Text(onPressedText),
        ),
      ],
    );
  }
}
