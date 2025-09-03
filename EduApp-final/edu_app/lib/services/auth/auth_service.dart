import 'package:edu_app/services/database/database_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

/*

ovaj file sluzi za autentifikaciju 

sve sto je vezano sa firebaseom nalazi se u ovom fileu

Login
register
logout
delete account


*/

class AuthService {
  //instanca auth servisa
  final _auth = FirebaseAuth.instance;

  //dohvati trenutnog korisnika i id
  User? getCurrentUser() => _auth.currentUser;
  String getCurrentUid() => _auth.currentUser!.uid;

  //login sa emailom i sifrom
  Future<UserCredential> loginEmailPassword(String email, password) async {
    //pokusaj logina
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential;
    }
    //dohvati greske
    on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  //registracija
  Future<UserCredential> registerEmailPassword(String email, password) async {
    //pokusaj logina
    try {
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      return userCredential;
    }
    //dohvati greske
    on FirebaseAuthException catch (e) {
      throw Exception(e.code);
    }
  }

  //logout
  Future<void> logout() async {
    await _auth.signOut();
  }

  //delete
  Future<void> deleteAccount() async {
    //dohvati user id
    User? user = getCurrentUser();

    if (user != null) {
      //za brisanje potrebne su 2 stvari, brisanje korisnika iz firebasea i korisnikove auth detalje
      //prvo izbrisi korisnikove podatke iz firebase
      await DatabaseService().deleteUserInfoFromFirebase(user.uid);

      //izbrisi autentikaciju
      await user.delete();
    }
  }
}
