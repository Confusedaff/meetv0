import 'dart:math';
import 'package:flutter_riverpod/legacy.dart';
import 'package:meetv0/model/meeting_model.dart';

class MeetinNotifier extends StateNotifier<MeetingState> {
  MeetinNotifier()
      : super(
          MeetingState(
            isMicOff: false, // initially
            isCameraOff: false,
            roomID: Random()
                .nextInt(999999)
                .toString(), // random 6-digit number for foomID
          ), // MeetingState
        );

  // turn mic On/Off
  void toggleMic(bool value) {
    state = state.copyWith(isMicOff: value);
  }

  // turn camera on/off
  void toggleCamera(bool value) {
    state = state.copyWith(isCameraOff: value);
  }
}

// Riverpod provider for MeetingNotifier
// autoDispose = cleras state when not used anymore

final meetingProvider =
    StateNotifierProvider.autoDispose<MeetinNotifier, MeetingState>((ref) {
  return MeetinNotifier();
});
