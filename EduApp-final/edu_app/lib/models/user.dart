/*
Profil usera -> kasnije ga upisujemo u database service
-uid
-ime
-email
-username
-opis
-slika profila
-role (teacher/student) - ADDED
*/
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String name;
  final String email;
  final String username;
  final String bio;
  final String role; // Added role field

  UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    required this.username,
    required this.bio,
    required this.role, // Added role parameter
  });

  //firebase -> app
  //convert firestore document to a user profile tako da se moze koristiti u nasem app
  factory UserProfile.fromDocument(DocumentSnapshot doc) {
    return UserProfile(
      uid: doc['uid'],
      name: doc['name'],
      email: doc['email'],
      username: doc['username'],
      bio: doc['bio'],
      role: doc['role'] ?? 'student', // Added with default value
    );
  }

  // app -> firebase
  //convert user profile to a map tako da se moze spremiti u firestoreu
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'username': username,
      'bio': bio,
      'role': role, // Added role to map
    };
  }

  void add(UserProfile followerProfiles) {}
}
