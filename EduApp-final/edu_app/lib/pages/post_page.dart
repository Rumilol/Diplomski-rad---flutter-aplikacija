/*
POST PAGE

pokazuje postove i komentare na tom postu
 */

import 'package:edu_app/components/my_comment_tile.dart';
import 'package:edu_app/components/my_post_tile.dart';
import 'package:edu_app/helper/navigate_pages.dart';
import 'package:edu_app/models/post.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PostPage extends StatefulWidget {
  final Post post;
  const PostPage({super.key, required this.post});

  @override
  State<PostPage> createState() => _PostPageState();
}

class _PostPageState extends State<PostPage> {
  //provider baze podataka
  //listening provider "slusa" za promjene
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  //dok database provider izvrsava funkcije
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  //UI
  @override
  Widget build(BuildContext context) {
    final allComments = listeningProvider.getComments(widget.post.id);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        //title: Text(widget.post.message),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),

      //
      body: ListView(
        children: [
          MyPostTile(
            post: widget.post,
            onUserTap: () => goUserPage(context, widget.post.uid),
            onPostTap: () {},
          ),

          //komentari
          allComments.isEmpty
              ?
                //nema komentara
                Center(child: Text("No comments yet.."))
              : ListView.builder(
                  itemCount: allComments.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    //dohvati komentare
                    final comment = allComments[index];

                    //vrati comment title ui
                    return MyCommentTile(
                      comment: comment,
                      onUserTap: () => goUserPage(context, comment.uid),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
