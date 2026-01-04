import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/home/join.dart';
import 'package:meetv0/feature/home/meeting.dart';
import 'package:meetv0/util/colors_util.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bodyColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 130,
            width: double.infinity,
            color: appBarColor,
            padding: const EdgeInsets.only(left: 20, top: 50),
            child: Row(
              children: [
                Container(
                  height: 42,
                  width: 42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    image: DecorationImage(
                      fit: BoxFit.cover,
                      image: NetworkImage(
                        FirebaseAuth.instance.currentUser?.photoURL ?? "",
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  "Home",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 25),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                meetFeatures(
                  Colors.orangeAccent,
                  FontAwesomeIcons.video,
                  "Meet",
                  () {
                    NavigationHelper.push(context, NewMeetingScreen());
                  },
                ),
                meetFeatures(
                  Colors.blue,
                  FontAwesomeIcons.solidSquarePlus,
                  "Join",
                  () {
                    NavigationHelper.push(context, JoinMeeting());
                  },
                ),
                meetFeatures(
                  Colors.blue,
                  FontAwesomeIcons.calendarDay,
                  "Schedule",
                  () {},
                ),
                meetFeatures(
                  Colors.blue,
                  FontAwesomeIcons.share,
                  "Share",
                  () {},
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget meetFeatures(
  Color color,
  IconData icon,
  String title,
  VoidCallback onTap,
) {
  return GestureDetector(
    onTap: onTap,
    child: Column(
      children: [
        Container(
          height: 70,
          width: 70,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: Colors.white, size: 30),
        ),
        const SizedBox(height: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  );
}