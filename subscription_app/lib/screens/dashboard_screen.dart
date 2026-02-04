import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  final auth = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("CRM Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              Navigator.pushReplacement(
                  context, MaterialPageRoute(builder: (_) => LoginScreen()));
            },
          )
        ],
      ),
      body: const Center(
        child: Text("Welcome to CRM", style: TextStyle(fontSize: 20)),
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import '../services/auth_service.dart';

// class HomeScreen extends StatelessWidget {
//   const HomeScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text("Employee Dashboard"),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.logout),
//             onPressed: () async {
//               await AuthService().logout();
//               Navigator.pop(context);
//             },
//           )
//         ],
//       ),
//       body: const Center(
//         child: Text(
//           "Welcome! Subscription is active ✅",
//           style: TextStyle(fontSize: 18),
//         ),
//       ),
//     );
//   }
// }
