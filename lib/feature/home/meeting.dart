import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meetv0/provider/new_meeting_provider.dart';
import 'package:meetv0/resource/start_meeting_method.dart';
import 'package:meetv0/util/colors_util.dart';
import 'package:meetv0/widgets/custom_button.dart';

class NewMeetingScreen extends ConsumerStatefulWidget {
  const NewMeetingScreen({super.key});

  @override
  ConsumerState<NewMeetingScreen> createState() =>
      _NewMeetingScreenState();
}

class _NewMeetingScreenState extends ConsumerState<NewMeetingScreen> {
  // Controllers for meeting id and name
  late TextEditingController meetingIdController;
  late TextEditingController nameController;

  @override
  void initState() {
    super.initState();

    // read initial meeting state
    final meetingState = ref.read(meetingProvider);

    // pre fill meeting id with random generated roomId
    meetingIdController =
        TextEditingController(text: meetingState.roomID);

    // pre fill name with user's displayName from google login
    nameController = TextEditingController(
      text: FirebaseAuth.instance.currentUser?.displayName ?? "",
    );
  }

  @override
  void dispose() {
    meetingIdController.dispose();
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final meetingState = ref.watch(meetingProvider);
    return Scaffold(
      backgroundColor: bodyColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: const Text("Start a Meeting"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Meeting ID (read-only)
            SizedBox(
              height: 60,
              child: TextField(
                controller: meetingIdController,
                readOnly: true,
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.green.withAlpha(30),
                  border: InputBorder.none,
                  hintText: "Meeting Id: ${meetingState.roomID}",
                  hintStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Name field
            SizedBox(
              height: 60,
              child: TextField(
                controller: nameController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Your Name",
                ),
              ),
            ),
          SwitchListTile.adaptive(
            title: Text("Mute Microphone"),
            value: meetingState.isMicOff,
            onChanged: (val) =>
                ref.read(meetingProvider.notifier).toggleMic(val),
          ),
          SwitchListTile.adaptive(
            title: Text("Turn off Camera"),
            value: meetingState.isCameraOff,
            onChanged: (val) =>
                ref.read(meetingProvider.notifier).toggleCamera(val),
          ),
          CustomButton(
            text: "Start a Meeting",
            onPressed: () {
              startMeeting(ref, context, nameController);
            },
          ),
          ],
        ),
      ),
    );
  }
}