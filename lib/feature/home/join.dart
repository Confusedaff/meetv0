import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:meetv0/provider/join_meeting_provider.dart';
import 'package:meetv0/resource/join_meeting_method.dart';
import 'package:meetv0/util/colors_util.dart';
import 'package:meetv0/widgets/custom_button.dart';

class JoinMeeting extends ConsumerStatefulWidget {
  const JoinMeeting({super.key});

  @override
  ConsumerState<JoinMeeting> createState() => _JoinMeetingState();
}

class _JoinMeetingState extends ConsumerState<JoinMeeting> {
  late TextEditingController meetingIdController;
  late TextEditingController nameController;

  @override
  void initState() {
    super.initState();
    meetingIdController = TextEditingController();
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
    final state = ref.watch(joinMeetingProvider);
    final notifier = ref.read(joinMeetingProvider.notifier);
    
    return Scaffold(
      backgroundColor: bodyColor,
      appBar: AppBar(
        backgroundColor: appBarColor,
        title: const Text("Join a Meeting"),
      ),
      body: SingleChildScrollView( // ✅ Add scroll to prevent overflow
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ Meeting ID field (should be FIRST)
            SizedBox(
              height: 60,
              child: TextField(
                controller: meetingIdController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.green.withAlpha(30),
                  border: InputBorder.none,
                  hintText: "Enter Meeting ID", // ✅ Clear hint
                  labelText: "Meeting ID", // ✅ Add label
                  hintStyle: const TextStyle(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ✅ Name field (should be SECOND)
            SizedBox(
              height: 60,
              child: TextField(
                controller: nameController,
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "Your Name",
                  labelText: "Your Name", // ✅ Add label
                ),
              ),
            ),
            
            const SizedBox(height: 10),
            
            // Error message display
            if (state.errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 10),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(
                  state.errorMessage!,
                  style: const TextStyle(color: Colors.red),
                  textAlign: TextAlign.center,
                ),
              ),
            
            const SizedBox(height: 10),
            
            SwitchListTile.adaptive(
              title: const Text("Mute Microphone"),
              value: state.isMicOff,
              onChanged: notifier.toggleMic,
            ),
            SwitchListTile.adaptive(
              title: const Text("Turn off Camera"),
              value: state.isCameraOff,
              onChanged: notifier.toggleCamera,
            ),
            
            const SizedBox(height: 20),
            
            if (state.isLoading)
              const CircularProgressIndicator()
            else
              CustomButton(
                text: "Join a Meeting",
                onPressed: () async {
                  // ✅ Debug print to verify correct controllers
                  print("Meeting ID from controller: '${meetingIdController.text.trim()}'");
                  print("Name from controller: '${nameController.text.trim()}'");
                  
                  await joinMeeting(
                    ref,
                    context,
                    nameController,
                    meetingIdController,
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}