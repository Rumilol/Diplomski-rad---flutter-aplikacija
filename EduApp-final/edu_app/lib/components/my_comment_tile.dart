/*
COMMENT TILE

widget sluzi za prikaz komentara ispod postova 

 */

import 'package:edu_app/models/comment.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyCommentTile extends StatelessWidget {
  final Comment comment;
  final void Function()? onUserTap;

  const MyCommentTile({
    super.key,
    required this.comment,
    required this.onUserTap,
  });

  //options
  void _showOptions(BuildContext context) {
    //Postove jedino mogu brisati korisnici kojih su ih napisali ili administrator
    String currentUid = AuthService().getCurrentUid();
    final bool isOwnComment = comment.uid == currentUid;

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              // comment belongs to current user
              if (isOwnComment)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Delete"),
                  onTap: () async {
                    //pop option box
                    Navigator.pop(context);

                    //brisanje posta
                    await Provider.of<DatabaseProvider>(
                      context,
                      listen: false,
                    ).deleteComment(comment.id, comment.postId);
                  },
                )
              //post does not belog to user
              else ...[
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: const Text("Report"),
                  onTap: () {
                    //pop option box
                    Navigator.pop(context);

                    //dodati report funkciju
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.block),
                  title: const Text("Block User"),
                  onTap: () {
                    //pop option box
                    Navigator.pop(context);

                    //dodati blokiranje korisnika
                  },
                ),
              ],

              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text("Cancel"),
                onTap: () {},
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      //IZGLED POST BOXEVA--------------------------------------------
      //
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
      //
      padding: const EdgeInsets.all(20),
      //
      decoration: BoxDecoration(
        //boja tilea
        color: Theme.of(context).colorScheme.tertiary,
        borderRadius: BorderRadius.circular(8),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //GORNJI DIO-------------------------------------------------
          GestureDetector(
            onTap: onUserTap,
            child: Row(
              children: [
                //slika profila
                Icon(
                  Icons.person,
                  color: Theme.of(context).colorScheme.primary,
                ),

                const SizedBox(height: 10),

                //ime
                Text(
                  comment.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(width: 5),

                //username handle
                Text(
                  '@${comment.username}',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                const Spacer(),

                //brisanje komentara
                GestureDetector(
                  onTap: () => _showOptions(context),
                  child: const Icon(
                    Icons.more_horiz,
                    //color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 15),

          //PORUKA--------------------------------------------------
          Text(
            comment.message,
            style: TextStyle(
              color: Theme.of(context).colorScheme.inversePrimary,
            ),
          ),
        ],
      ),
    );
  }
}
