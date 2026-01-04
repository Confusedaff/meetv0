import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/home/meeting_room_screen.dart';
import 'package:meetv0/provider/new_meeting_provider.dart';

void startMeeting(
  WidgetRef ref,
  BuildContext context,
  TextEditingController nameController,
) async {
  // current logged-in firebase user
  final currentUser = FirebaseAuth.instance.currentUser;

  // read state from meetingProvider
  final state = ref.read(meetingProvider);

  // create a new room document in firestore
  // in this room collection we have mainly store a roomId, and check it during joining the other user
  // if match the room id then call will happen on the same room.
  await FirebaseFirestore.instance.collection("rooms").doc(state.roomID).set({
    "createdBy": currentUser?.uid, // who created the room,
    "hostId": currentUser?.uid,    // host user id,
    "hostName": currentUser?.displayName,
    "timestamp": FieldValue.serverTimestamp(),
    "roomId": state.roomID,        // unique room id every time
  });

  // Navigate directly to meeting RoomScreen (host joins instantly),
  NavigationHelper.pushReplacement(
    context, 
    MeetingRoomScreen(
      name: nameController.text,
      roomId: state.roomID, 
      isMicOff: state.isMicOff, 
      isCameraOff: state.isCameraOff, 
      isHost: true
      ),
    );
}
