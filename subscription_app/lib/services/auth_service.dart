// import 'package:firebase_auth/firebase_auth.dart';

// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   Future<User?> login(String email, String password) async {
//     final result = await _auth.signInWithEmailAndPassword(
//       email: email,
//       password: password,
//     );
//     return result.user;
//   }

//   Future<void> logout() async {
//     await _auth.signOut();
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Future<void> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    final userDoc = await _db.collection("users").doc(cred.user!.uid).get();

    if (!userDoc.data()!["isActive"]) {
      throw "Account disabled";
    }

    final companyDoc = await _db
        .collection("companies")
        .doc(userDoc["companyId"])
        .get();

    if (!companyDoc["isActive"] ||
        companyDoc["subscriptionEnd"].toDate().isBefore(DateTime.now())) {
      throw "Subscription expired";
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
  }
}
