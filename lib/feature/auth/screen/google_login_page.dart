import 'package:flutter/material.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/auth/service/sign_in_method.dart';
import 'package:meetv0/feature/home/main_screen.dart';
import 'package:meetv0/util/colors_util.dart';
import 'package:meetv0/util/util.dart';

class GoogleLoginScreen extends StatefulWidget {
  const GoogleLoginScreen({super.key});

  @override
  _GoogleLoginScreenState createState() => _GoogleLoginScreenState();
}

class _GoogleLoginScreenState extends State<GoogleLoginScreen> {
  bool _isLoading = false;

  Future<void> _signInWithGoogle() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final userCredential =
          await GoogleSignInService.signInWithGoogle();
      if (!mounted) return;
      if (userCredential != null) {
        if (!mounted) return;
        NavigationHelper.pushReplacement(context, AppMainScreen());
        print('User signed in: ${userCredential.user ?. displayName}');
        print(
            'User signed in: ${userCredential.user?.displayName}');
      }
    } catch (e) {
      if (!mounted) return;
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "Google Login failed",
      );
      print('Sign in error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  @override
Widget build(BuildContext context) {
  Size size = MediaQuery.of(context).size;
  return Scaffold(
    backgroundColor: bodyColor,
    body: SafeArea(
      child: Column(
        children: [
          // Image.asset(
          //   "assets/meet cover image.jpg",
          //   height: size.height * 0.56,
          //   fit: BoxFit.cover,
          // ),
         SizedBox(height: size.height * 0.13),
          _isLoading
              ? CircularProgressIndicator()
              : SizedBox(
                  width: double.maxFinite,
                  child: ElevatedButton.icon(
                    onPressed: _signInWithGoogle,
                    icon: Image.network(
                      'https://upload.wikimedia.org/wikipedia/commons/thumb/c/c1/Google_%22G%22_logo.svg/120px-Google_%22G%22_logo.svg.png',
                      height: 25,
                      width: 40,
                    ),
                    label: Text(
                      'Sign in with Google',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.black,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      backgroundColor: appBarColor,
                      padding: EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ), 
                ),
        ],
      ), 
    ),
  );
}
}
