import 'package:flutter/material.dart';

/*
Settings komponenta
*/
class MySettingsTile extends StatelessWidget {
  final String title;
  final Widget action;

  const MySettingsTile({super.key, required this.title, required this.action});

  @override
  Widget build(BuildContext context) {
    //List tile
    return Container(
      decoration: BoxDecoration(
        //boja
        color: Theme.of(context).colorScheme.secondary,

        // kutevi
        borderRadius: BorderRadius.circular(12),
      ),
      //margina
      margin: const EdgeInsets.only(left: 25, right: 25, top: 10),

      //padding inside
      padding: EdgeInsets.all(25),

      //list tile
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children:
            // title
            [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold)),

              //action
              action,
            ],
      ),
    );
  }
}
