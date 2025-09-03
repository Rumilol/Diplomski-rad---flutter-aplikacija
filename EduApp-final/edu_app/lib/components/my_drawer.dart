import 'package:edu_app/components/my_drawer_tile.dart';
import 'package:edu_app/pages/profile_page.dart';
import 'package:edu_app/pages/search_page.dart';
import 'package:edu_app/pages/settings_page.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyDrawer extends StatelessWidget {
  MyDrawer({super.key});

  //auth service
  final _auth = AuthService();

  //log out
  void logout(BuildContext context) async {
    try {
      // Clear cached provider data first
      final databaseProvider = Provider.of<DatabaseProvider>(
        context,
        listen: false,
      );
      databaseProvider.clearAllData();

      // Then logout from Firebase
      await _auth.logout();

      // Force navigation to login (backup in case AuthGate doesn't respond)
      if (context.mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
      }
    } catch (e) {
      print("Logout error: $e");
      // Show error dialog if needed
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Logout failed: $e")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25.0),
          child: Column(
            children: [
              //app logo
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 50.0),
                child: Icon(
                  Icons.rocket,
                  size: 60,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              //divider line
              Divider(
                indent: 25,
                endIndent: 25,
                color: Theme.of(context).colorScheme.secondary,
              ),
              const SizedBox(height: 10),
              //home
              MyDrawerTile(title: "H O M E", icon: Icons.home, onTap: () {}),
              //profile
              MyDrawerTile(
                title: "P R O F I L E",
                icon: Icons.person,
                onTap: () {
                  //popa menu jer smo vec na njemmu
                  Navigator.pop(context);
                  //go to profile page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ProfilePage(uid: _auth.getCurrentUid()),
                    ),
                  );
                },
              ),
              //search
              MyDrawerTile(
                title: "S E A R C H",
                icon: Icons.search,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const SearchPage()),
                  );
                },
              ),
              //settings
              MyDrawerTile(
                title: "S E T T I N G S",
                icon: Icons.settings,
                onTap: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => SettingsPage()),
                  );
                },
              ),
              const SizedBox(height: 350),
              //logout
              MyDrawerTile(
                title: "L O G   O U T",
                icon: Icons.logout,
                onTap: () => logout(context), // Pass context to logout method
              ),
            ],
          ),
        ),
      ),
    );
  }
}
