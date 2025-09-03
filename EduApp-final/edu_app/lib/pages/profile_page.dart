import 'package:edu_app/components/my_bio_box.dart';
import 'package:edu_app/components/my_follow_button.dart';
import 'package:edu_app/components/my_input_alert_box.dart';
import 'package:edu_app/components/my_post_tile.dart';
import 'package:edu_app/components/my_profile_stats.dart';
import 'package:edu_app/helper/navigate_pages.dart';
import 'package:edu_app/models/user.dart';
import 'package:edu_app/pages/follow_list_page.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/*

profil korisnika sa zadanim uidem

*/
class ProfilePage extends StatefulWidget {
  final String uid;

  const ProfilePage({super.key, required this.uid});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  //providers
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  //User info
  UserProfile? user;
  String currentUserId = AuthService().getCurrentUid();

  //text controller
  final _bioTextController = TextEditingController();

  //loading
  bool _isloading = true;

  //isFollowing state
  bool _isFollowing = false;

  //on loading
  @override
  void initState() {
    super.initState();

    //looad userinfo
    loadUser();
  }

  Future<void> loadUser() async {
    // get the user profile info
    user = await databaseProvider.userProfile(widget.uid);

    //ucitaj pratitelje i osobe koje prate korisnika
    await databaseProvider.loadUserFollowers(widget.uid);
    await databaseProvider.loadUserFollowing(widget.uid);

    //updateaj following u firebaseu
    _isFollowing = databaseProvider.isFollowing(widget.uid);

    //kraj loadinga
    setState(() {
      _isloading = false;
    });
  }
  //show edit bio box

  void _showEditBioBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: _bioTextController,
        hintText: "Edit bio...",
        onPressed: saveBio,
        onPressedText: "Save",
      ),
    );
  }

  //SAVE BIO
  Future<void> saveBio() async {
    //loading
    setState(() {
      _isloading = true;
    });

    //updateanje bio-a
    await databaseProvider.updateBio(_bioTextController.text);

    //reload korisnika
    await loadUser();

    //done loading
    setState(() {
      _isloading = false;
    });
  }

  //toggle follow
  Future<void> toggleFollow() async {
    if (_isFollowing) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("Unfollow"),
          content: const Text("Are you sure you want to unfollow?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await databaseProvider.unFollowUser(widget.uid);
              },
              child: const Text("Yes"),
            ),
          ],
        ),
      );
    } else {
      await databaseProvider.followUser(widget.uid);
    }

    //update isFollowing
    setState(() {
      _isFollowing = !_isFollowing;
    });
  }

  // Helper method to get role display info
  Map<String, dynamic> getRoleDisplayInfo(String role) {
    switch (role.toLowerCase()) {
      case 'professor':
        return {
          'text': 'Professor',
          'icon': Icons.school,
          'color': Colors.blue,
        };
      case 'student':
        return {'text': 'Student', 'icon': Icons.person, 'color': Colors.green};
      default:
        return {'text': 'Student', 'icon': Icons.person, 'color': Colors.green};
    }
  }

  //buildanje UI appa
  @override
  Widget build(BuildContext context) {
    //listen za postove usera
    final allUserPosts = listeningProvider.filterUserPosts(widget.uid);

    //listen za broj pratitelja
    final followerCount = listeningProvider.getFollowerCount(widget.uid);
    final followingCount = listeningProvider.getFollowingCount(widget.uid);

    //listen u slucaju ako se promijeni
    _isFollowing = listeningProvider.isFollowing(widget.uid);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      //app bar
      appBar: AppBar(
        title: Text(_isloading ? '' : user!.name),
        //boja
        foregroundColor: Theme.of(context).colorScheme.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => goHomePage(context),
        ),
      ),

      //body
      body: ListView(
        children: [
          //username korisnika
          Center(
            child: Text(
              _isloading ? '' : '@${user!.username}',
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),

          const SizedBox(height: 10),

          // Role Display
          if (!_isloading && user != null)
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: getRoleDisplayInfo(
                    user?.role ?? 'student',
                  )['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: getRoleDisplayInfo(user?.role ?? 'student')['color'],
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      getRoleDisplayInfo(user?.role ?? 'student')['icon'],
                      size: 16,
                      color: getRoleDisplayInfo(
                        user?.role ?? 'student',
                      )['color'],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      getRoleDisplayInfo(user?.role ?? 'student')['text'],
                      style: TextStyle(
                        color: getRoleDisplayInfo(
                          user?.role ?? 'student',
                        )['color'],
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 25),

          //slika profila
          Center(
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(25),
              ),
              padding: const EdgeInsets.all(25),
              child: Icon(
                Icons.person,
                size: 60,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),

          const SizedBox(height: 25),

          //broj postova/pratitelja/osoba koje prate
          MyProfileStats(
            postCount: allUserPosts.length,
            followerCount: followerCount,
            followingCount: followingCount,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FollowListPage(uid: widget.uid),
              ),
            ),
          ),

          //button za pracenje
          if (user != null && user!.uid != currentUserId)
            MyFollowButton(onPressed: toggleFollow, isFollowing: _isFollowing),

          //edit bio
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "BIO",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),

                //button namjestamo na nacin da samo korisnik moze svoj bio editati ne svi korisnici koji pristupe profilu
                if (user != null && user!.uid == currentUserId)
                  GestureDetector(
                    onTap: _showEditBioBox,
                    child: Icon(
                      Icons.settings,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
              ],
            ),
          ),
          //bio
          const SizedBox(height: 8),

          MyBioBox(text: _isloading ? '...' : user!.bio),

          Padding(
            padding: const EdgeInsets.only(left: 25, top: 25),
            child: Text(
              "Posts",
              style: TextStyle(color: Theme.of(context).colorScheme.primary),
            ),
          ),

          const SizedBox(height: 8),

          //objave korisnika
          allUserPosts.isEmpty
              ?
                //ako je prazan
                const Center(child: Text("No posts yet!"))
              :
                //ako nije onda dobivamo popis postova
                ListView.builder(
                  itemCount: allUserPosts.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemBuilder: (context, index) {
                    final post = allUserPosts[index];
                    return MyPostTile(
                      post: post,
                      onUserTap:
                          () {}, //on user tap za profile page nije potreban posto smo vec na tom profilu
                      onPostTap: () => goPostPage(context, post),
                    );
                  },
                ),
        ],
      ),
    );
  }
}
