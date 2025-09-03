//Ovaj navigator nam sluzi kako bi koristili funkcije onUserTap i onPostTap

import 'package:edu_app/pages/account_settings_page.dart';
import 'package:edu_app/pages/blocked_users_page.dart';
import 'package:edu_app/pages/home_page.dart';
import 'package:edu_app/pages/post_page.dart';
import 'package:edu_app/pages/profile_page.dart';
import 'package:flutter/material.dart';

import '../models/post.dart';

void goUserPage(BuildContext context, String uid) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => ProfilePage(uid: uid)),
  );
}

void goPostPage(BuildContext context, Post post) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => PostPage(post: post)),
  );
}

void goBlockedUsersPage(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => BlockedUsersPage()),
  );
}

void goAccountSettingsPage(BuildContext context) {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => AccountSettingsPage()),
  );
}

//navigacija za odlazak na homepage, na taj nacin reloada sve podatke
//npr podaci za follow/unfollow se dobro spremaju u firebaseu ali ne prikazuju
//na ovaj nacin to zaobilazimo
void goHomePage(BuildContext context) {
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (context) => HomePage()),

    //zadrzava prvu rutu (auth gate)
    (route) => route.isFirst,
  );
}
