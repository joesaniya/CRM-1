import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import '../services/subscription_service.dart';
import '../services/push_notification_service.dart';

import 'dashboard_screen.dart';
import 'subscription_expired_screen.dart';

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  final auth = AuthService();
  final subService = SubscriptionService();

  bool loading = false;

  Future<void> login() async {
    setState(() => loading = true);

    try {
      // 1️⃣ Login
      await auth.login(emailCtrl.text, passCtrl.text);

      // 2️⃣ Get logged-in user
      final user = FirebaseAuth.instance.currentUser!;

      // 3️⃣ Fetch user document
      final userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();

      final companyId = userDoc['companyId'];

      // 4️⃣ Init push notifications
      await PushNotificationService().init(companyId);

      // 5️⃣ Check subscription
      final valid = await subService.isSubscriptionValid();

      // 6️⃣ Navigate
      if (!valid) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => SubscriptionExpiredScreen()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => DashboardScreen()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: emailCtrl,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passCtrl,
              obscureText: true,
              decoration: const InputDecoration(labelText: "Password"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : login,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text("Login"),
            ),
          ],
        ),
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import '../services/auth_service.dart';
// import '../services/subscription_service.dart';
// import 'dashboard_screen.dart';
// import 'subscription_expired_screen.dart';

// class LoginScreen extends StatefulWidget {
//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final emailCtrl = TextEditingController();
//   final passCtrl = TextEditingController();

//   final auth = AuthService();
//   final subService = SubscriptionService();

//   bool loading = false;

//   Future<void> login() async {
//     setState(() => loading = true);
//     try {
//       await auth.login(emailCtrl.text, passCtrl.text);
//       final valid = await subService.isSubscriptionValid();

//       if (!valid) {
//         Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//                 builder: (_) => SubscriptionExpiredScreen()));
//       } else {
//         Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => DashboardScreen()));
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context)
//           .showSnackBar(SnackBar(content: Text(e.toString())));
//     }
//     setState(() => loading = false);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Login")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(controller: emailCtrl, decoration: const InputDecoration(labelText: "Email")),
//             TextField(controller: passCtrl, obscureText: true, decoration: const InputDecoration(labelText: "Password")),
//             const SizedBox(height: 20),
//             ElevatedButton(
//               onPressed: loading ? null : login,
//               child: loading
//                   ? const CircularProgressIndicator()
//                   : const Text("Login"),
//             )
//           ],
//         ),
//       ),
//     );
//   }
// }
// // import 'package:flutter/material.dart';
// // import '../services/auth_service.dart';
// // import '../services/subscription_service.dart';
// // import 'dashboard_screen.dart';
// // import 'subscription_expired_screen.dart';

// // class LoginScreen extends StatefulWidget {
// //   @override
// //   State<LoginScreen> createState() => _LoginScreenState();
// // }

// // class _LoginScreenState extends State<LoginScreen> {
// //   final emailController = TextEditingController();
// //   final passwordController = TextEditingController();

// //   final auth = AuthService();
// //   final subscription = SubscriptionService();

// //   bool loading = false;

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text("Login")),
// //       body: Padding(
// //         padding: const EdgeInsets.all(20),
// //         child: Column(
// //           children: [
// //             TextField(
// //               controller: emailController,
// //               decoration: const InputDecoration(labelText: "Email"),
// //             ),
// //             TextField(
// //               controller: passwordController,
// //               obscureText: true,
// //               decoration: const InputDecoration(labelText: "Password"),
// //             ),
// //             const SizedBox(height: 20),
// //             ElevatedButton(
// //               onPressed: loading ? null : login,
// //               child: loading
// //                   ? const CircularProgressIndicator()
// //                   : const Text("Login"),
// //             )
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   Future<void> login() async {
// //     setState(() => loading = true);

// //     try {
// //       final user = await auth.login(
// //         emailController.text,
// //         passwordController.text,
// //       );

// //       if (user == null) return;

// //       final allowed = await subscription.canLogin(user.uid);

// //       if (!allowed) {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(builder: (_) => const ExpiredScreen()),
// //         );
// //       } else {
// //         Navigator.pushReplacement(
// //           context,
// //           MaterialPageRoute(builder: (_) => const HomeScreen()),
// //         );
// //       }
// //     } catch (e) {
// //       ScaffoldMessenger.of(context)
// //           .showSnackBar(SnackBar(content: Text(e.toString())));
// //     }

// //     setState(() => loading = false);
// //   }
// // }
