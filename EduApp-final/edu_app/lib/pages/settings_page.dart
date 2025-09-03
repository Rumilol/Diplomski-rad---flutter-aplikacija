import 'package:edu_app/components/my_settings_tile.dart';
import 'package:edu_app/helper/navigate_pages.dart';
import 'package:edu_app/themes/theme_provider.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/*

SETTINGS STRANICE

dark i light mode
blokiranje
opcenito settins acc

 */
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    //scafold
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,

      //appbar
      appBar: AppBar(
        title: Text("S E T T I N G S"),
        foregroundColor: Theme.of(context).colorScheme.primary,
      ),

      //body
      body: Column(
        children: [
          //dark mode
          MySettingsTile(
            title: "Dark Mode",
            action: CupertinoSwitch(
              onChanged: (value) => Provider.of<ThemeProvider>(
                context,
                listen: false,
              ).toggleTheme(),
              value: Provider.of<ThemeProvider>(
                context,
                listen: false,
              ).isDarkMode,
            ),
          ),
          //Blocked users
          MySettingsTile(
            title: "Blocked Users",
            action: GestureDetector(
              onTap: () => goBlockedUsersPage(context),
              child: Icon(
                Icons.arrow_forward,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),

          //Account settings
          MySettingsTile(
            title: "Account Settings",
            action: IconButton(
              onPressed: () => goAccountSettingsPage(context),
              icon: Icon(
                Icons.arrow_forward,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
