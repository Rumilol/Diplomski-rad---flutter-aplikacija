/*
LISTA BLOKIRANIH KORISNIKA
 */

import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  State<BlockedUsersPage> createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  //provider baze podataka
  //listening provider "slusa" za promjene
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  //dok database provider izvrsava funkcije
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    loadBlockedUsers();
  }

  Future<void> loadBlockedUsers() async {
    await databaseProvider.loadBlockedUsers();
  }

  //Show confirm unblock box
  void _showUnblockConfirmationBox(String userId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Unblock User"),
        content: const Text("Are you sure you want to unblock this user?"),
        actions: [
          //cancel
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          //unblock buton
          TextButton(
            onPressed: () async {
              Navigator.pop(context);

              await databaseProvider.unblockUser(userId);

              //ako je report uspjesan onda
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text("User unblocked!")));
            },
            child: const Text("Unblock"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    //listen za blokirane korisnike
    final listeningProvider = Provider.of<DatabaseProvider>(context);
    final blockedUsers = listeningProvider.blockedUsers;
    //sca
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      //appbar
      appBar: AppBar(
        title: const Text("Blocked users"),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),

      body: blockedUsers.isEmpty
          ? const Center(child: Text("No blocked users.."))
          : ListView.builder(
              itemCount: blockedUsers.length,
              itemBuilder: (context, index) {
                //dohvati usere
                final user = blockedUsers[index];

                //vrati kao ListTile UI
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text('@${user.username}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.block),
                    onPressed: () => _showUnblockConfirmationBox(user.uid),
                  ),
                );
              },
            ),
    );
  }
}
