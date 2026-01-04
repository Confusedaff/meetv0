import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/home/waiting__room.dart';
import 'package:meetv0/provider/join_meeting_provider.dart';
import 'package:meetv0/util/util.dart';

Future<void> joinMeeting(
  WidgetRef ref,
  BuildContext context,
  TextEditingController nameController,
  TextEditingController meetingIdController,
) async {
  final meetingId = meetingIdController.text
      .trim()
      .replaceAll(RegExp(r'\s+'), '');
  final name = nameController.text.trim();

  final notifier = ref.read(joinMeetingProvider.notifier);

  // validation
  if (meetingId.isEmpty || name.isEmpty) {
    notifier.setError("Room ID and name are required");
    return;
  }

  notifier.setLoading(true);

  try {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      notifier.setError("User not authenticated");
      return;
    }

    final joinState = ref.read(joinMeetingProvider);
    final micOff = joinState.isMicOff;
    final camOff = joinState.isCameraOff;

    final roomRef =
        FirebaseFirestore.instance.collection("rooms").doc(meetingId);

    // ✅ Add debug logging
    print("========== JOIN MEETING DEBUG ==========");
    print("Attempting to join room: '$meetingId'");
    print("Meeting ID length: ${meetingId.length}");
    
    final doc = await roomRef.get();
    print("Document exists: ${doc.exists}");

    if (!doc.exists) {
      // ✅ Get all available rooms
      final allRooms = await FirebaseFirestore.instance
          .collection("rooms")
          .get();
      final roomIds = allRooms.docs.map((d) => d.id).toList();
      
      print("Available rooms in Firestore: $roomIds");
      print("Entered room ID: '$meetingId'");
      print("Does list contain entered ID: ${roomIds.contains(meetingId)}");
      print("========================================");
      
      notifier.setError("No such Room Id found");

      if (!context.mounted) return;
      showAppSnackbar(
        context: context,
        type: SnackbarType.error,
        description: "No such Room Id found to join. Available: ${roomIds.join(', ')}",
      );
      return;
    }

    print("Room found! Document data: ${doc.data()}");
    print("========================================");

    await roomRef.collection("waitingList").doc(user.uid).set({
      "name": name,
      "status": "waiting",
      "joinedAt": FieldValue.serverTimestamp(),
    });

    notifier.setLoading(false);

    if (!context.mounted) return;

    NavigationHelper.push(
      context,
      WaitingScreen(
        roomId: meetingId,
        userId: user.uid,
        micOff: micOff,
        camOff: camOff,
      ),
    );

    showAppSnackbar(
      context: context,
      type: SnackbarType.success,
      description: "Waiting for admin approval",
    );
  } catch (e) {
    print("Error joining meeting: $e");
    notifier.setError(e.toString());
  }
}