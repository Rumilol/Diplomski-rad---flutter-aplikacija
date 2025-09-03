/*

DATABASE PROVIDER


Sluzi kako bi odvojili rukovanje firestore podaticma i nas UI aplikacije

-Database service  klasa tj file upravlja podatcima iz firebasea i u firebase
-Provider nam sluzi za prikazivanje tih podataka u nasoj aplikaciji

-Koristeci ovu metodu  kod nam je puno uredniji pogotovo sto nam broj stranica raste
ako ikad zelimo promijeniti backend naseg programa mozemo putem ove klase

ovom metodom procesiramo zahtjeve od database servisa

*/

import 'package:edu_app/models/comment.dart';
import 'package:edu_app/models/post.dart';
import 'package:edu_app/models/user.dart';
import 'package:edu_app/services/auth/auth_service.dart';
import 'package:edu_app/services/database/database_service.dart';
import 'package:flutter/foundation.dart';

class DatabaseProvider extends ChangeNotifier {
  //dohvacamo servise iz baze i auth

  final _auth = AuthService();
  final _db = DatabaseService();

  //USER PROFILE
  //dohvacamo user profil sa specificnim uidem

  Future<UserProfile?> userProfile(String uid) => _db.getUserFromFirebase(uid);

  //update user bio

  Future<void> updateBio(String bio) => _db.updateUserBioInFirebase(bio);

  /*
  OBJAVE
  */

  //local list of posts
  List<Post> _allPosts = [];
  List<Post> _followingPosts = [];

  //dohvati (get) postove
  List<Post> get allPost => _allPosts;
  List<Post> get followingPosts => _followingPosts;

  //post poruka
  Future<void> postMessage(String message) async {
    //post message u firebaseu
    await _db.postMessageInFirebase(message);

    //ponovno ucitaj podatke iz firebasea
    await loadAllPosts();
  }

  //dohvati sve postove
  Future<void> loadAllPosts() async {
    //dohavaca iz firebasea
    final allPosts = await _db.getAllPostsFromFirebase();

    //dohvati blokced user ids
    final blockedUserIds = await _db.getBlockedUidsFromFirebase();

    //azuriranje podataka, ako je user blokiran nece bit pokazan
    _allPosts = allPosts
        .where((post) => !blockedUserIds.contains(post.uid))
        .toList();

    loadFollowingPosts();

    //like data
    initilazeLikeMap();

    //update ui
    notifyListeners();
  }

  //dohvati postove za specificnog usera
  List<Post> filterUserPosts(String uid) {
    return _allPosts.where((post) => post.uid == uid).toList();
  }

  //loadaj follower posteve
  Future<void> loadFollowingPosts() async {
    String currentUid = _auth.getCurrentUid();
    //dohvati listu uideva korisnika koje trenutni user prati
    final followingUserIds = await _db.getFollowingUidsFromFirebase(currentUid);
    _followingPosts = _allPosts
        .where((post) => followingUserIds.contains(post.uid))
        .toList();

    notifyListeners();
  }

  //delete post
  Future<void> deletePost(String postid) async {
    //delete
    await _db.deletePostFromFirebase(postid);

    //ponovno ucitaj
    await loadAllPosts();
  }

  /*
    LIKEOVI
   */

  //lokalna mapa za pracenje likeova na svakom postu
  Map<String, int> _likeCounts = {};

  //lokalna lista za pracenje postova koje je likeao korisnik
  List<String> _likedPosts = [];

  //provjera da li trenutni korisnik ima ovaj post likean
  bool isPostLikedByCurrentUser(String postId) => _likedPosts.contains(postId);

  //dohvati broj likeova za post
  int getLikeCount(String postId) => _likeCounts[postId] ?? 0;

  //
  void initilazeLikeMap() {
    //uid trenutnog korisnika
    final currentuserID = _auth.getCurrentUid();
    //clear lokalno kad se novi user log ina
    _likedPosts.clear();

    //za svaki post dobivamo podatke o likevoima
    for (var post in _allPosts) {
      //updateaj mapu sa brojem likekova
      _likeCounts[post.id] = post.likeCount;
      //ako je korisnik likeao
      if (post.likedBy.contains(currentuserID)) {
        //dodaj ovu objavu u lokalnu listu
        _likedPosts.add(post.id);
      }
    }
  }

  //prvo loklano spremamo te onda u firebaseu

  //omogucivanje likeova
  Future<void> toggleLike(String postId) async {
    /*

    */
    //spremanje
    final likedPostsOriginal = _likedPosts;
    final likeCountsOriginal = _likeCounts;

    //izvrsi like ili unlike
    if (_likedPosts.contains(postId)) {
      _likedPosts.remove(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) - 1;
    } else {
      _likedPosts.add(postId);
      _likeCounts[postId] = (_likeCounts[postId] ?? 0) + 1;
    }

    //lokalni update Uia
    notifyListeners();

    //database update za likeove
    try {
      await _db.toggleLikeInFirebase(postId);
    } catch (e) {
      _likedPosts = likedPostsOriginal;
      _likeCounts = likeCountsOriginal;

      notifyListeners();
    }
  }

  /*
  KOMENTARI
   */

  //lista komentara(lokalna)

  final Map<String, List<Comment>> _comments = {};

  List<Comment> getComments(String postId) => _comments[postId] ?? [];

  //dohvacanje podataka iz baze za objavu
  Future<void> loadComments(String postId) async {
    //get svi komentari
    final allComments = await _db.getCommentsFromFirebase(postId);

    //update
    _comments[postId] = allComments;

    notifyListeners();
  }

  //add comment
  Future<void> addComment(String postId, message) async {
    await _db.addCommentInFirebase(postId, message);

    await loadComments(postId);
  }

  //delete post
  Future<void> deleteComment(String commentId, postId) async {
    //delete
    await _db.deleteCommentInFirebase(commentId);

    //ponovno ucitaj
    await loadComments(postId);
  }

  //SETTINGS

  //lista blokiranih korinsika
  List<UserProfile> _blockedUsers = [];

  //get listu
  List<UserProfile> get blockedUsers => _blockedUsers;

  //dohvati listu blokiranih iz firebasea
  Future<void> loadBlockedUsers() async {
    //get listu ideva
    final blockedUserIds = await _db.getBlockedUidsFromFirebase();
    //get cijeli listu blokiranih korisnika koristeci id
    final blockedUserData = await Future.wait(
      blockedUserIds.map((id) => _db.getUserFromFirebase(id)),
    );

    _blockedUsers = blockedUserData.whereType<UserProfile>().toList();

    notifyListeners();
  }

  //blokiraj
  Future<void> blockUser(String userId) async {
    //ucini blok
    await _db.blockUserInFirebase(userId);
    await loadBlockedUsers();

    //ponovno ucitaj
    await loadAllPosts();

    //azuriraj
    notifyListeners();
  }

  //unblokiraj
  Future<void> unblockUser(String blockedUserId) async {
    //ucini unblock
    await _db.unblockUserInFirebase(blockedUserId);
    await loadBlockedUsers();

    await loadAllPosts();

    notifyListeners();
  }

  //report
  Future<void> reportUser(String postId, userId) async {
    await _db.reportUserInFirebase(postId, userId);
  }

  /* 
  FOLLOW-pratitelji(uid)
   */

  //lokalno
  //prvi string je za  uid, onda za svaki uid imamo listu profila koji ih prate
  final Map<String, List<String>> _followers = {};
  final Map<String, List<String>> _following = {};
  final Map<String, int> _followerCount = {};
  final Map<String, int> _followingCount = {};

  //get counts for followers & following
  int getFollowerCount(String uid) => _followerCount[uid] ?? 0;
  int getFollowingCount(String uid) => _followingCount[uid] ?? 0;

  //ucitaj pratitelje
  Future<void> loadUserFollowers(String uid) async {
    //get the list of follower
    final listOfFollowerUids = await _db.getFollowerUidsFromFirebase(uid);

    //update lokalnu datu
    _followers[uid] = listOfFollowerUids;
    _followerCount[uid] = listOfFollowerUids.length;

    notifyListeners();
  }

  //ucitaj pracene profile
  Future<void> loadUserFollowing(String uid) async {
    //get the list of following
    final listOfFollowingUids = await _db.getFollowingUidsFromFirebase(uid);

    //update lokalnu datu
    _following[uid] = listOfFollowingUids;
    _followingCount[uid] = listOfFollowingUids.length;

    notifyListeners();
  }

  //zaprati
  Future<void> followUser(String targetUserId) async {
    final currentUserId = _auth.getCurrentUid();

    //zapocni stanje sa praznom listom ako je null
    _following.putIfAbsent(currentUserId, () => []);
    _followers.putIfAbsent(targetUserId, () => []);
    //if petlja, zaprati ako korisnik trenutno nije pratitelj, te ga dodaj u follow listu
    //updateaj broj pratitelja i onda ga dodaj u listu trenutno pracenih profila, te update
    if (!_followers[targetUserId]!.contains(currentUserId)) {
      _followers[targetUserId]?.add(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) + 1;
      _following[currentUserId]?.add(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) + 1;
    }
    //updateUI
    notifyListeners();

    //nakon sto je usto je UI updatean sa lokalnim podatcima updateamo firebase
    try {
      await _db.followUserInFirebase(targetUserId);

      await loadUserFollowers(currentUserId);

      await loadUserFollowing(currentUserId);
    }
    //u slucaju greske vracamo se na originalno stanje
    catch (e) {
      _followers[targetUserId]?.remove(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) - 1;
      _following[currentUserId]?.remove(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) - 1;
      notifyListeners();
    }
  }

  //prestani pratiti
  Future<void> unFollowUser(String targetUserId) async {
    final currentUserId = _auth.getCurrentUid();
    _following.putIfAbsent(currentUserId, () => []);
    _followers.putIfAbsent(targetUserId, () => []);

    if (_followers[targetUserId]!.contains(currentUserId)) {
      _followers[targetUserId]?.remove(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 1) - 1;
      _following[currentUserId]?.remove(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 1) - 1;
    }
    notifyListeners();

    try {
      await _db.unFollowUserInFirebase(targetUserId);

      await loadUserFollowers(currentUserId);

      await loadUserFollowing(currentUserId);
    }
    //u slucaju greske vracamo se na originalno stanje
    catch (e) {
      _followers[targetUserId]?.add(currentUserId);
      _followerCount[targetUserId] = (_followerCount[targetUserId] ?? 0) + 1;
      _following[currentUserId]?.add(targetUserId);
      _followingCount[currentUserId] =
          (_followingCount[currentUserId] ?? 0) + 1;
      notifyListeners();
    }
  }

  //provjera ako trenutni korinsik prati targetanog korisnika
  bool isFollowing(String uid) {
    final currentUserId = _auth.getCurrentUid();
    return _followers[uid]?.contains(currentUserId) ?? false;
  }

  /*
  Mapa followera

   */

  final Map<String, List<UserProfile>> _followersProfile = {};
  final Map<String, List<UserProfile>> _followingProfile = {};

  //dohvati
  List<UserProfile> getListOfFollowersProfile(String uid) =>
      _followersProfile[uid] ?? [];

  List<UserProfile> getListOfFollowingProfile(String uid) =>
      _followingProfile[uid] ?? [];

  //ucitaj follower
  Future<void> loadUserFollowerProfiles(String uid) async {
    try {
      //dohvati listu
      final followerIds = await _db.getFollowerUidsFromFirebase(uid);
      //kreiraj listu
      List<UserProfile> followerProfiles = [];
      //potrazi po follower idu
      for (String followerId in followerIds) {
        UserProfile? followerProfile = await _db.getUserFromFirebase(
          followerId,
        );
        //dodaj profil sljedbenika
        if (followerProfile != null) {
          followerProfiles.add(followerProfile);
        }
      }
      //update
      _followersProfile[uid] = followerProfiles;
      //ui
      notifyListeners();
    } catch (e) {}
  }

  //ucitaj follower
  Future<void> loadUserFollowingProfiles(String uid) async {
    try {
      //dohvati listu
      final followingIds = await _db.getFollowingUidsFromFirebase(uid);
      //kreiraj listu
      List<UserProfile> followingProfiles = [];
      //potrazi po following idu
      for (String followingId in followingIds) {
        UserProfile? followingProfile = await _db.getUserFromFirebase(
          followingId,
        );
        //dodaj profil sljedbenika
        if (followingProfile != null) {
          followingProfiles.add(followingProfile);
        }
      }
      //update lokalno
      _followingProfile[uid] = followingProfiles;
      //ui
      notifyListeners();
    } catch (e) {}
  }

  //SEARCH
  //lista pretrazivanja
  List<UserProfile> _searchResults = [];
  //dohvati
  List<UserProfile> get searchResult => _searchResults;

  Future<void> SearchUsers(String searchTerm) async {
    try {
      //pretrazi korisnika u firebaseu
      final results = await _db.searchUsersInFirebase(searchTerm);
      _searchResults = results;
      notifyListeners();
    } catch (e) {
      print(e);
    }
  }

  //Clearanje data prilikom logouta
  void clearAllData() {
    // Clear all cached data
    _allPosts.clear();
    _followingPosts.clear();
    _likeCounts.clear();
    _likedPosts.clear();
    _comments.clear();
    _blockedUsers.clear();
    _followers.clear();
    _following.clear();
    _followerCount.clear();
    _followingCount.clear();
    _followersProfile.clear();
    _followingProfile.clear();
    _searchResults.clear();

    // Notify listeners to update UI
    notifyListeners();
  }
}
