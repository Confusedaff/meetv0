import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:meetv0/feature/auth/screen/google_login_page.dart';
import 'package:meetv0/feature/home/main_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      return const AppMainScreen();
    } else {
      return const GoogleLoginScreen();
    }
  }
}
