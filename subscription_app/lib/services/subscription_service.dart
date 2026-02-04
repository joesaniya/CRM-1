import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubscriptionService {
  final _db = FirebaseFirestore.instance;

  Future<bool> isSubscriptionValid() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;

    final userDoc = await _db.collection("users").doc(uid).get();
    if (!userDoc.exists || userDoc["isActive"] != true) return false;

    final companyId = userDoc["companyId"];
    final companyDoc =
        await _db.collection("companies").doc(companyId).get();

    if (!companyDoc.exists) return false;
    if (companyDoc["isActive"] != true) return false;

    final endDate = companyDoc["subscriptionEnd"].toDate();
    return endDate.isAfter(DateTime.now());
  }
}


// import 'package:cloud_firestore/cloud_firestore.dart';

// class SubscriptionService {
//   final FirebaseFirestore _db = FirebaseFirestore.instance;

//   Future<bool> canLogin(String userId) async {
//     final userDoc = await _db.collection('users').doc(userId).get();
//     if (!userDoc.exists) return false;

//     final companyId = userDoc['companyId'];

//     final companyDoc =
//         await _db.collection('companies').doc(companyId).get();

//     if (!companyDoc.exists) return false;

//     final isActive = companyDoc['isActive'];
//     final endDate =
//         (companyDoc['subscriptionEnd'] as Timestamp).toDate();

//     if (!isActive) return false;
//     if (DateTime.now().isAfter(endDate)) return false;

//     return true;
//   }
// }
