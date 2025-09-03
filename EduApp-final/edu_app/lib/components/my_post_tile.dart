/*
POST TILE UI

ovaj widget nam sluzi za izgled nasih postova

- treba dodati funkciju za kliktanje na postove
onPostTap funkcija kako bi otvorili post
onUserTap funkcija kako bi otvorili profil korisnika
*/

import 'package:edu_app/components/my_input_alert_box.dart';
import 'package:edu_app/helper/time.dart';
import 'package:edu_app/models/post.dart';
import 'package:edu_app/models/user.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:edu_app/services/database/database_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyPostTile extends StatefulWidget {
  final Post post;
  final void Function()? onUserTap;
  final void Function()? onPostTap;

  const MyPostTile({
    super.key,
    required this.post,
    required this.onUserTap,
    required this.onPostTap,
  });

  @override
  State<MyPostTile> createState() => _MyPostFileState();
}

class _MyPostFileState extends State<MyPostTile> {
  //provider
  late final listeningProvider = Provider.of<DatabaseProvider>(context);
  late final databaseProvider = Provider.of<DatabaseProvider>(
    context,
    listen: false,
  );

  // User profile for role display
  UserProfile? postAuthor;
  UserProfile? currentUserProfile;

  //on startup
  @override
  void initState() {
    super.initState();
    _loadComments();
    _loadPostAuthor();
    _loadCurrentUser();
  }

  // Load post author to get their role
  Future<void> _loadPostAuthor() async {
    try {
      postAuthor = await databaseProvider.userProfile(widget.post.uid);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print("Error loading post author: $e");
    }
  }

  // Load current logged-in user's profile
  Future<void> _loadCurrentUser() async {
    try {
      final uid = AuthService().getCurrentUid();
      currentUserProfile = await databaseProvider.userProfile(uid);
      if (mounted) {
        setState(() {});
      }
    } catch (e) {
      print("Error loading current user profile: $e");
    }
  }

  // Helper method to get role display info
  Map<String, dynamic> getRoleDisplayInfo(String? role) {
    switch (role?.toLowerCase()) {
      case 'professor':
        return {'text': 'Professor', 'color': Colors.blue};
      case 'student':
        return {'text': 'Student', 'color': Colors.green};
      default:
        return {'text': 'Student', 'color': Colors.green};
    }
  }

  //lajk
  void _toggleLikePost() async {
    try {
      await databaseProvider.toggleLike(widget.post.id);
    } catch (e) {
      print(e);
    }
  }

  //text controller
  final _commentController = TextEditingController();

  //komentar _newCommentBox
  void _openNewCommentBox() {
    showDialog(
      context: context,
      builder: (context) => MyInputAlertBox(
        textController: _commentController,
        hintText: "Write a comment here...",
        onPressed: () async {
          await _addComment();
        },
        onPressedText: "Post",
      ),
    );
  }

  //korisnik zeli dodat komentar
  Future<void> _addComment() async {
    if (_commentController.text.trim().isEmpty) return;
    try {
      await databaseProvider.addComment(
        widget.post.id,
        _commentController.text.trim(),
      );
    } catch (e) {
      print(e);
    }
  }

  //ucitavanje komentara
  Future<void> _loadComments() async {
    await databaseProvider.loadComments(widget.post.id);
  }

  //options
  void _showOptions() {
    String currentUid = AuthService().getCurrentUid();
    final bool isOwnPost = widget.post.uid == currentUid;
    final bool isProfessor = currentUserProfile?.role == 'professor';

    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              // vlastiti post ili ucitelj moze obrisati
              if (isOwnPost || isProfessor)
                ListTile(
                  leading: const Icon(Icons.delete),
                  title: const Text("Delete"),
                  onTap: () async {
                    Navigator.pop(context);
                    await databaseProvider.deletePost(widget.post.id);
                  },
                ),

              // ako nije vlasnik posta (ucitelj ili student), može prijaviti ili blokirati korisnika
              if (!isOwnPost) ...[
                ListTile(
                  leading: const Icon(Icons.flag),
                  title: const Text("Report"),
                  onTap: () {
                    Navigator.pop(context);
                    _reportPostConfirmationBox();
                  },
                ),

                ListTile(
                  leading: const Icon(Icons.block),
                  title: const Text("Block User"),
                  onTap: () {
                    Navigator.pop(context);
                    _blockUserConfirmationBox();
                  },
                ),
              ],

              ListTile(
                leading: const Icon(Icons.cancel),
                title: const Text("Cancel"),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  //report konfirmacija
  void _reportPostConfirmationBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Report Post"),
        content: const Text("Are you sure you want to report this post?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await databaseProvider.reportUser(
                widget.post.id,
                widget.post.uid,
              );
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Report successful!")),
              );
            },
            child: const Text("Report"),
          ),
        ],
      ),
    );
  }

  //blokiranje korisnika konfirmacija
  void _blockUserConfirmationBox() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Block User"),
        content: const Text("Are you sure you want to block this user?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await databaseProvider.blockUser(widget.post.uid);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Block successful!")),
              );
            },
            child: const Text("Block"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool likedByCurrentUser = listeningProvider.isPostLikedByCurrentUser(
      widget.post.id,
    );
    int likeCount = listeningProvider.getLikeCount(widget.post.id);
    int commentCount = listeningProvider.getComments(widget.post.id).length;

    return GestureDetector(
      onTap: widget.onPostTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 5),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.secondary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GestureDetector(
              onTap: widget.onUserTap,
              child: Row(
                children: [
                  Icon(
                    Icons.person,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              widget.post.name,
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.inversePrimary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (postAuthor != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: getRoleDisplayInfo(
                                    postAuthor!.role,
                                  )['color'].withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: getRoleDisplayInfo(
                                      postAuthor!.role,
                                    )['color'],
                                    width: 0.5,
                                  ),
                                ),
                                child: Text(
                                  getRoleDisplayInfo(postAuthor!.role)['text'],
                                  style: TextStyle(
                                    color: getRoleDisplayInfo(
                                      postAuthor!.role,
                                    )['color'],
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '@${widget.post.username}',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatTimestamp(widget.post.timestamp),
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: _showOptions,
                    child: const Icon(Icons.more_horiz),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            Text(
              widget.post.message,
              style: TextStyle(
                color: Theme.of(context).colorScheme.inversePrimary,
              ),
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                SizedBox(
                  width: 260,
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: _toggleLikePost,
                        child: likedByCurrentUser
                            ? Icon(Icons.favorite, color: Colors.red)
                            : Icon(
                                Icons.favorite_border,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                      ),
                      const SizedBox(width: 5),
                      Text(likeCount.toString()),
                    ],
                  ),
                ),
                Row(
                  children: [
                    GestureDetector(
                      onTap: _openNewCommentBox,
                      child: Icon(Icons.comment_outlined),
                    ),
                    const SizedBox(width: 5),
                    Text(commentCount.toString()),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
