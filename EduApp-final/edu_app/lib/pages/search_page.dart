/*
Pretrazivanje 
 */
import 'package:edu_app/components/my_user_tile.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final _searchController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    //provider
    final databaseProvider = Provider.of<DatabaseProvider>(
      context,
      listen: false,
    );
    final listeningProvider = Provider.of<DatabaseProvider>(context);
    //
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: "Search for users here!",
            hintStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
            border: InputBorder.none,
          ),
          //trazenje se pokrece kada korisnik upise nesto
          onChanged: (value) {
            if (value.isNotEmpty) {
              databaseProvider.SearchUsers(value);
            } else {
              databaseProvider.SearchUsers("");
            }
          },
        ),
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: listeningProvider.searchResult.isEmpty
          ?
            //ako je lsita prazna
            Center(child: Text("No users found..."))
          :
            //ako pronadje
            ListView.builder(
              itemCount: listeningProvider.searchResult.length,
              itemBuilder: (context, index) {
                //dohvaca trazenog korisnika
                final user = listeningProvider.searchResult[index];
                return MyUserTile(user: user);
              },
            ),
    );
  }
}
