import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:meetv0/common_router.dart';
import 'package:meetv0/feature/home/main_screen.dart';
import 'package:meetv0/feature/home/waiting_approval_screen.dart'; 
import 'package:meetv0/key.dart';
import 'package:meetv0/provider/join_meeting_provider.dart';
import 'package:meetv0/provider/meeting_room_provider.dart';
import 'package:meetv0/provider/new_meeting_provider.dart';
import 'package:meetv0/util/colors_util.dart';
import 'package:zego_uikit_prebuilt_video_conference/zego_uikit_prebuilt_video_conference.dart';

class MeetingRoomScreen extends ConsumerStatefulWidget {
  final String name;
  final String roomId;
  final bool isMicOff;
  final bool isCameraOff;
  final bool isHost;

  const MeetingRoomScreen({
    super.key,
    required this.name,
    required this.roomId,
    required this.isMicOff,
    required this.isCameraOff,
    required this.isHost,
  });

  @override
  ConsumerState<MeetingRoomScreen> createState() => _MeetingRoomScreenState();
}

class _MeetingRoomScreenState extends ConsumerState<MeetingRoomScreen> {

  /// ---------------- MEMBER LIST UI ----------------
  Widget buildMemberList(String hostId, List<ZegoUIKitUser> currentUsers) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          /// header
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.keyboard_arrow_down_outlined,
                  size: 30,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                "Members (${ZegoUIKit().getAllUsers().length})",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),
          const Divider(color: Colors.black26),
          const SizedBox(height: 5),

          /// participant list
          Expanded(
            child: StreamBuilder<List<ZegoUIKitUser>>(
              stream: ZegoUIKit().getUserListStream(),
              initialData: currentUsers,
              builder: (_, snapshot) {
                final participants = snapshot.data ?? [];

                if (participants.isEmpty) {
                  return const Center(
                    child: Text(
                      "No participants yet",
                      style: TextStyle(color: Colors.white),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: participants.length,
                  itemBuilder: (context, index) {
                    final user = participants[index];
                    final isHostUser = user.id == hostId;

                    return ListTile(
                      leading: StreamBuilder<DocumentSnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("users")
                            .doc(user.id)
                            .snapshots(),
                        builder: (_, userSnapshot) {
                          String? photoUrl;

                          if (userSnapshot.hasData &&
                              userSnapshot.data!.exists) {
                            final data = userSnapshot.data!.data()
                                as Map<String, dynamic>?;
                            photoUrl = data?['photoURL'];
                          }

                          if (photoUrl == null &&
                              user.id ==
                                  FirebaseAuth
                                      .instance.currentUser?.uid) {
                            photoUrl = FirebaseAuth
                                .instance.currentUser?.photoURL;
                          }

                          return CircleAvatar(
                            radius: 20,
                            backgroundColor: Colors.white,
                            backgroundImage: NetworkImage(
                              photoUrl ??
                                  "https://cdn.pixabay.com/photo/2023/02/18/11/00/icon-7797704_640.png",
                            ),
                          );
                        },
                      ),
                      title: Text(
                        user.name +
                            (user.id ==
                                    FirebaseAuth
                                        .instance.currentUser?.uid
                                ? " (You)"
                                : "") +
                            (isHostUser ? " (Host)" : ""),
                        style: const TextStyle(color: Colors.white),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final elapsedTime = ref.watch(meetingRoomProvider).elapsedTime;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Stack(
          children: [
            ZegoUIKitPrebuiltVideoConference(
              appID: appid,
              appSign: appsignin,
              userID: firebaseUser?.uid ?? "",
              userName: widget.name,
              conferenceID: widget.roomId.trim(),
              config: ZegoUIKitPrebuiltVideoConferenceConfig()
                ..turnOnCameraWhenJoining = !widget.isCameraOff
                ..turnOnMicrophoneWhenJoining = !widget.isMicOff
                ..layout = ZegoLayout.gallery()

                /// ---------------- TOP BAR ----------------
                ..topMenuBarConfig = ZegoTopMenuBarConfig(
                  isVisible: true,
                  backgroundColor: Colors.transparent,
                  buttons: const [
                    ZegoMenuBarButtonName.switchCameraButton,
                    ZegoMenuBarButtonName.toggleScreenSharingButton,
                  ],
                )

                /// ---------------- LEAVE ----------------
                ..onLeave = () {
                  ZegoUIKit().leaveRoom();
                  ref.invalidate(meetingProvider);
                  ref.invalidate(meetingRoomProvider);
                  ref.invalidate(joinMeetingProvider);
                  NavigationHelper.pushReplacement(
                    context,
                    AppMainScreen(),
                  );
                }

                /// ---------------- BOTTOM BAR ----------------
                ..bottomMenuBarConfig = ZegoBottomMenuBarConfig(
                  buttons: [
                    ZegoMenuBarButtonName.toggleMicrophoneButton,
                    ZegoMenuBarButtonName.toggleCameraButton,
                    ZegoMenuBarButtonName.leaveButton,
                    ZegoMenuBarButtonName.chatButton,
                  ],
                  extendButtons: [
                    // ✅ Members list button
                    IconButton(
                      icon: const Icon(Icons.group, color: Colors.white),
                      onPressed: () async {
                        final roomSnapshot = await FirebaseFirestore.instance
                            .collection("rooms")
                            .doc(widget.roomId)
                            .get();

                        final hostId = roomSnapshot['hostId'];
                        final users = ZegoUIKit().getAllUsers();

                        showModalBottomSheet(
                          context: context,
                          backgroundColor: bottomSheetColor,
                          shape: const RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          builder: (_) => buildMemberList(hostId, users),
                        );
                      },
                    ),
                    
                    // ✅ Waiting approval button (only for host)
                    if (widget.isHost)
                      StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection("rooms")
                            .doc(widget.roomId)
                            .collection("waitingList")
                            .where("status", isEqualTo: "waiting")
                            .snapshots(),
                        builder: (context, snapshot) {
                          final waitingCount = snapshot.data?.docs.length ?? 0;
                          
                          return Stack(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.pending, color: Colors.white),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => WaitingApprovalScreen(
                                        roomId: widget.roomId,
                                        appBarColor: appBarColor,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              if (waitingCount > 0)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Text(
                                      '$waitingCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                  ],
                ),
            ),

            /// host-only room info
            if (widget.isHost)
              Positioned(
                top: 16,
                left: 20,
                child: Text(
                  "Room ID: ${widget.roomId}  $elapsedTime",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w500,
                    fontSize: 16,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}