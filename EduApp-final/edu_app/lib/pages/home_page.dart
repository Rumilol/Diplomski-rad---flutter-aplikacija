import 'package:edu_app/components/my_drawer.dart';
import 'package:edu_app/components/my_input_alert_box.dart';
import 'package:edu_app/components/my_post_tile.dart';
import 'package:edu_app/helper/navigate_pages.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/post.dart';

/* 
HOME PAGE APLIKLACIJE


*/
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  //provider baze podataka
  //listening provider "slusa" za promjene
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  //dok database provider izvrsava funkcije
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  //text controller
  final _messageController = TextEditingController();

  //startup
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    //load postova
    loadAllPosts();
  }

  //

  Future<void> loadAllPosts() async {
    await databaseProvider.loadAllPosts();
  }

  //message box
  void _openPostMessageBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: _messageController,
        hintText: "Whats on your mind?",
        onPressed: () async {
          //upisivanje u bazu podataka
          await postMessage(_messageController.text);
        },
        onPressedText: "Post",
      ),
    );
  }

  //korisnik zeli postati poruku
  Future<void> postMessage(String message) async {
    await databaseProvider.postMessage(message);
  }

  //UI
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        drawer: MyDrawer(),
        //APP bar
        appBar: AppBar(
          title: const Text("H O M E"),
          foregroundColor: Theme.of(context).colorScheme.primary,
          bottom: TabBar(
            dividerColor: Colors.transparent,
            labelColor: Theme.of(context).colorScheme.primary,
            unselectedLabelColor: Theme.of(context).colorScheme.primary,
            indicatorColor: Theme.of(context).colorScheme.primary,
            tabs: [
              Tab(text: "For you"),
              Tab(text: "Following"),
            ],
          ),
        ),

        //Button
        floatingActionButton: FloatingActionButton(
          onPressed: _openPostMessageBox,
          child: const Icon(Icons.add),
        ),

        //body postova
        body: TabBarView(
          children: [
            _buildPostList(listeningProvider.allPost),
            _buildPostList(listeningProvider.followingPosts),
          ],
        ),
      ),
    );
  }

  //list ui
  Widget _buildPostList(List<Post> posts) {
    return posts.isEmpty
        ?
          //u slucaju da je post lista prazna dobivamo poruku
          const Center(child: Text("Nothing here..."))
        //post lista nije prazna
        : ListView.builder(
            itemCount: posts.length,
            itemBuilder: (context, index) {
              //dohvati individualni post
              final post = posts[index];

              //vraca se kao post tile ui
              return MyPostTile(
                post: post,
                onUserTap: () => goUserPage(context, post.uid),
                onPostTap: () => goPostPage(context, post),
              );
            },
          );
  }
}
