import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/home/meeting_room_screen.dart';
import 'package:meetv0/provider/waiting_room_provider.dart';
import 'package:meetv0/widgets/dots.dart';

class WaitingScreen extends ConsumerWidget {
  final String roomId;
  final String userId;
  final bool micOff;
  final bool camOff;

  const WaitingScreen({
    super.key,
    required this.roomId,
    required this.userId,
    required this.micOff,
    required this.camOff,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusAsync = ref.watch(approvalStatusProvider((roomId, userId)));

    return statusAsync.when(
      data: (data) {
        final String? status = data?['status'];
        final String? name = data?['name'];

        // ✅ Handle approval
        if (status == "approved") {
          // Navigate to meeting room
          WidgetsBinding.instance.addPostFrameCallback((_) {
            NavigationHelper.pushReplacement(
              context,
              MeetingRoomScreen(
                name: name ?? "Guest",
                roomId: roomId,
                isMicOff: micOff,
                isCameraOff: camOff,
                isHost: false,
              ),
            );
          });
        }

        // ✅ Handle rejection
        if (status == "rejected") {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text("Your request was rejected by the host"),
                backgroundColor: Colors.red,
              ),
            );
          });
        }

        // Default: waiting for approval
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text("Joining Meeting"),
            centerTitle: true,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Text(
                  "Waiting for host approval",
                  style: TextStyle(fontSize: 18),
                ),
                SizedBox(height: 20),
                ThreeBouncingDot(
                  color: Colors.blue,
                  size: 20,
                  duration: Duration(milliseconds: 500),
                ),
              ],
            ),
          ),
        );
      },
      error: (err, _) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 50),
              const SizedBox(height: 20),
              Text("Error: $err"),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Go Back"),
              ),
            ],
          ),
        ),
      ),
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
    );
  }
}