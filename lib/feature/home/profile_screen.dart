import 'package:flutter/material.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/auth/screen/google_login_page.dart';
import 'package:meetv0/feature/auth/service/sign_in_method.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            GoogleSignInService.signOut();
            NavigationHelper.pushReplacement(
              context,
              GoogleLoginScreen(),
            );
          },
          child: Icon(Icons.exit_to_app),
        ),
      ),
    );
  }
}