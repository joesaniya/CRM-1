import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class SubscriptionExpiredScreen extends StatelessWidget {
  final auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock, size: 80, color: Colors.red),
            const SizedBox(height: 20),
            const Text("Subscription Expired",
                style: TextStyle(fontSize: 22)),
            const SizedBox(height: 10),
            const Text("Please contact admin to renew"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await auth.logout();
                Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => LoginScreen()));
              },
              child: const Text("Logout"),
            )
          ],
        ),
      ),
    );
  }
}
// import 'package:flutter/material.dart';

// class ExpiredScreen extends StatelessWidget {
//   const ExpiredScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: Padding(
//           padding: const EdgeInsets.all(30),
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: const [
//               Icon(Icons.block, size: 80, color: Colors.red),
//               SizedBox(height: 20),
//               Text(
//                 "Subscription Expired",
//                 style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
//               ),
//               SizedBox(height: 10),
//               Text(
//                 "Please contact your company admin to renew the subscription.",
//                 textAlign: TextAlign.center,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
