/*
Koristit cmeo za tile prikaz korisnika
 */

import 'package:edu_app/models/user.dart';
import 'package:edu_app/pages/profile_page.dart';
import 'package:flutter/material.dart';

class MyUserTile extends StatelessWidget {
  final UserProfile user;
  const MyUserTile({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),

      padding: const EdgeInsets.all(5),

      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.secondary,
        borderRadius: BorderRadius.circular(8),
      ),

      child: ListTile(
        title: Text(user.name),
        titleTextStyle: TextStyle(color: Theme.of(context).colorScheme.primary),
        subtitle: Text('@${user.username}'),
        leading: Icon(
          Icons.person,
          color: Theme.of(context).colorScheme.primary,
        ),

        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfilePage(uid: user.uid)),
        ),

        trailing: Icon(
          Icons.arrow_forward,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
