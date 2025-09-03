/*
Database service

ova klasa se bavi svim podatcima iz firebasea


------------------------------------
-user profile
-post message
-likes
-comments
-stvari vezane za racun(report,block,delete)
-follow, unfollow
-search user

-tag (profesor/student)

*/

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:edu_app/models/comment.dart';
import 'package:edu_app/models/post.dart';
import 'package:edu_app/models/user.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DatabaseService {
  //instanca db i auth
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  /*
USER PROFILE

kada se novi user registrira, kreira se novi account, takodjer ti podaci se
spremaju u bazi da ih mozemo vidjeti na profilu

 */
  // save user info
  Future<void> saveUserInfoInFirebase({
    required String name,
    required String email,
    required String role, // Added role parameter
  }) async {
    //get current user ID
    String uid = _auth.currentUser!.uid;

    //extract username from email
    String username = email.split('@')[0];

    //create a user profile
    UserProfile user = UserProfile(
      uid: uid,
      name: name,
      email: email,
      username: username,
      bio: '',
      role: role, // Added role to user creation
    );

    //convert user into a map so we can store it in firebase
    final userMap = user.toMap();

    //save user info in firebase
    await _db.collection("Users").doc(uid).set(userMap);
  }

  // get user info
  Future<UserProfile?> getUserFromFirebase(String uid) async {
    try {
      //dohvati user doc iz firebasea
      DocumentSnapshot userDoc = await _db.collection("Users").doc(uid).get();

      //pretvori user doc u profil
      return UserProfile.fromDocument(userDoc);
    } catch (e) {
      print(e);
      return null;
    }
  }

  //update user bio
  Future<void> updateUserBioInFirebase(String bio) async {
    //current id
    String uid = AuthService().getCurrentUid();

    try {
      await _db.collection("Users").doc(uid).update({'bio': bio});
    } catch (e) {
      print(e);
    }
  }

  //delete
  Future<void> deleteUserInfoFromFirebase(String uid) async {
    WriteBatch batch = _db.batch();

    //brisanje user dokumenta(doc)
    DocumentReference userDoc = _db.collection("Users").doc(uid);
    batch.delete(userDoc);

    //brosanje korisnikovih postova
    QuerySnapshot userPosts = await _db
        .collection("Posts")
        .where('uid', isEqualTo: uid)
        .get();

    for (var post in userPosts.docs) {
      batch.delete(post.reference);
    }

    //brisanje komentara korisnika
    QuerySnapshot userComments = await _db
        .collection("Comments")
        .where('uid', isEqualTo: uid)
        .get();

    for (var comment in userComments.docs) {
      batch.delete(comment.reference);
    }

    //brisanje lajkova
    QuerySnapshot allPosts = await _db.collection("Posts").get();
    for (QueryDocumentSnapshot post in allPosts.docs) {
      Map<String, dynamic> postData = post.data() as Map<String, dynamic>;
      var likedBy = postData['likedBy'] as List<dynamic>? ?? [];

      if (likedBy.contains(uid)) {
        batch.update(post.reference, {
          'likedBy': FieldValue.arrayRemove([uid]),
          'likes': FieldValue.increment(-1),
        });
      }
    }

    //update

    //commit
    await batch.commit();
  }

  /*

  POST MESSAGE

*/
  // Post a message
  Future<void> postMessageInFirebase(String message) async {
    try {
      //dohvaca uid
      String uid = _auth.currentUser!.uid;
      //dobavi korisnikov profil
      UserProfile? user = await getUserFromFirebase(uid);
      //kreiraj novi post
      Post newPost = Post(
        id: '',
        uid: uid,
        name: user!.name,
        username: user.username,
        message: message,
        timestamp: Timestamp.now(),
        likeCount: 0,
        likedBy: [],
      );

      //convert post object -> map
      Map<String, dynamic> newPostMap = newPost.toMap();

      //add to firebase
      await _db.collection("Posts").add(newPostMap);
    }
    //catch any errors
    catch (e) {
      print(e);
    }
  }

  // Delete a post

  Future<void> deletePostFromFirebase(String postid) async {
    try {
      await _db.collection("Posts").doc(postid).delete();
    } catch (e) {
      print(e);
    }
  }

  // Dohvati all posts iz firebasea
  Future<List<Post>> getAllPostsFromFirebase() async {
    try {
      QuerySnapshot snapshot = await _db
          //collection -> Posts
          .collection("Posts")
          //razvrstati kronoloski
          .orderBy('timestamp', descending: true)
          //get data
          .get();

      // return vraca kao listu posteva
      return snapshot.docs.map((doc) => Post.fromDocument(doc)).toList();
    } catch (e) {
      return [];
    }
  }

  // Individualni post

  /*

  LIKEOVI

   */

  //Likeaj post
  Future<void> toggleLikeInFirebase(String postID) async {
    try {
      //dohvati uid
      String uid = _auth.currentUser!.uid;
      //idemo na dokument za ovaj post
      DocumentReference postDoc = _db.collection("Posts").doc(postID);

      //exectue like
      await _db.runTransaction((transaction) async {
        //dohvati post data
        DocumentSnapshot postSnapshot = await transaction.get(postDoc);

        //dohvati like od korisnika
        List<String> LikedBy = List<String>.from(postSnapshot['likedBy'] ?? []);

        //broj likeova
        int currentLikeCount = postSnapshot['likes'];

        //ako korisnik nije likeao objavu, u tom slucaju damo like
        if (!LikedBy.contains(uid)) {
          //dodaj korisnika u listu likeova
          LikedBy.add(uid);
          currentLikeCount++;
        }
        //ako je korisnik likeao objavu onda moze unlikeati
        else {
          //izbrisi korisnikov like
          LikedBy.remove(uid);
          currentLikeCount--;
        }
        //azuriranje firebasea
        transaction.update(postDoc, {
          'likes': currentLikeCount,
          'likedBy': LikedBy,
        });
      });
    } catch (e) {
      print(e);
    }
  }

  /*

  KOMENTARI

   */

  //dodavanje komentara
  Future<void> addCommentInFirebase(String postId, message) async {
    try {
      //dohvati korisnika uid
      String uid = _auth.currentUser!.uid;
      UserProfile? user = await getUserFromFirebase(uid);

      //kreiraj komentar objekt
      Comment newComment = Comment(
        id: '', //firebase automatski generira
        postId: postId,
        uid: uid,
        name: user!.name,
        username: user.username,
        message: message,
        timestamp: Timestamp.now(),
      );

      //prebacivanje u mapu
      //convert post object -> map
      Map<String, dynamic> newCommentMap = newComment.toMap();

      //add to firebase
      await _db.collection("Comments").add(newCommentMap);
    } catch (e) {
      print(e);
    }
  }

  //brisanje komentara
  Future<void> deleteCommentInFirebase(String commentId) async {
    try {
      await _db.collection("Comments").doc(commentId).delete();
    } catch (e) {
      print(e);
    }
  }

  //Dohvacanje komentara
  Future<List<Comment>> getCommentsFromFirebase(String postId) async {
    try {
      QuerySnapshot snapshot = await _db
          //collection -> Posts
          .collection("Comments")
          //razvrstati kronoloski
          .where("postId", isEqualTo: postId)
          //get data
          .get();

      // return vraca kao listu posteva
      return snapshot.docs.map((doc) => Comment.fromDocument(doc)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  /* Reportanje korisnika, blokiranje korisnika, brisanje korisnika */
  //reportanje
  Future<void> reportUserInFirebase(String postId, userId) async {
    //get user id
    final currentUserId = _auth.currentUser!.uid;

    //report
    final report = {
      'reportedBy': currentUserId,
      'messageId': postId,
      'messageOwnerId': userId,
      'timestamp': FieldValue.serverTimestamp(),
    };
    //uploadanje u firestore
    await _db.collection("Reports").add(report);
  }

  //blokiranje
  Future<void> blockUserInFirebase(String userId) async {
    final currentUserId = _auth.currentUser!.uid;

    await _db
        .collection("Users")
        .doc(currentUserId)
        .collection("BlockedUsers")
        .doc(userId)
        .set({});
  }

  //unblok
  Future<void> unblockUserInFirebase(String blockedUserId) async {
    final currentUserId = _auth.currentUser!.uid;

    await _db
        .collection("Users")
        .doc(currentUserId)
        .collection("BlockedUsers")
        .doc(blockedUserId)
        .delete();
  }

  //lista blokiranih usera
  Future<List<String>> getBlockedUidsFromFirebase() async {
    final currentUserId = _auth.currentUser!.uid;

    final snapshot = await _db
        .collection("Users")
        .doc(currentUserId)
        .collection("BlockedUsers")
        .get();

    return snapshot.docs.map((doc) => doc.id).toList();
  }

  /*

PRATITELJI

*/
  //Zaprati korisnika
  Future<void> followUserInFirebase(String uid) async {
    //dohvati
    final currentUserId = _auth.currentUser!.uid;

    //dodaj korisnika, trenutnoj listi pracenih profila trenutnom korinisku
    await _db
        .collection("Users")
        .doc(currentUserId)
        .collection("Following")
        .doc(uid)
        .set({});

    //sad obrnuto
    await _db
        .collection("Users")
        .doc(uid)
        .collection("Followers")
        .doc(currentUserId)
        .set({});
  }

  //Prestani pratiti
  Future<void> unFollowUserInFirebase(String uid) async {
    //dohvati
    final currentUserId = _auth.currentUser!.uid;

    //makni korisnika, trenutnoj listi pracenih profila trenutnom korinisku
    await _db
        .collection("Users")
        .doc(currentUserId)
        .collection("Following")
        .doc(uid)
        .delete();

    //sad obrnuto

    await _db
        .collection("Users")
        .doc(uid)
        .collection("Followers")
        .doc(currentUserId)
        .delete();
  }

  //dohvati pratitelje
  Future<List<String>> getFollowerUidsFromFirebase(String uid) async {
    //dohvacam listu
    final snapshot = await _db
        .collection("Users")
        .doc(uid)
        .collection("Followers")
        .get();

    //vracam popis
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  //dohvati koga korisnik prati
  Future<List<String>> getFollowingUidsFromFirebase(String uid) async {
    //dohvacam listu
    final snapshot = await _db
        .collection("Users")
        .doc(uid)
        .collection("Following")
        .get();

    //vracam popis
    return snapshot.docs.map((doc) => doc.id).toList();
  }

  //PRETRAZIVANJE
  Future<List<UserProfile>> searchUsersInFirebase(String searchTerm) async {
    try {
      QuerySnapshot snapshot = await _db
          .collection("Users")
          .where('username', isGreaterThanOrEqualTo: searchTerm)
          .where('username', isLessThanOrEqualTo: '$searchTerm\uf8ff')
          .get();

      return snapshot.docs.map((doc) => UserProfile.fromDocument(doc)).toList();
    } catch (e) {
      return [];
    }
  }
}
