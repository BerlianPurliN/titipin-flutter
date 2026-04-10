import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:titipin/pages/Auth/login.dart';
import 'firebase_options.dart';
import 'package:titipin/pages/Auth/auth_wrapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:titipin/routes/app_routes.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TITIPIN',
      onGenerateRoute: AppRoutes.onGenerateRoute,
      debugShowCheckedModeBanner: false,
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator(color: Colors.orange,)),
            );
          }

          if (snapshot.hasData) {
            return const AuthWrapper();
          }

          return const LoginPage();
        },
      ),
    );
  }
}
