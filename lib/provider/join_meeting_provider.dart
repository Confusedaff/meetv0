import 'package:flutter_riverpod/legacy.dart';
import 'package:meetv0/model/join_meeting_model.dart';

class JoinMeetingNotifier extends StateNotifier<JoinMeetingState> {
  JoinMeetingNotifier() : super(JoinMeetingState.initial());

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void toggleMic(bool value) {
    if (_disposed) return;
    state = state.copyWith(isMicOff: value);
  }

  void toggleCamera(bool value) {
    if (_disposed) return;
    state = state.copyWith(isCameraOff: value);
  }

  void setLoading(bool value) {
    if (_disposed) return;
    state = state.copyWith(isLoading: value, errorMessage: null);
  }

  void setError(String? message) {
    if (_disposed) return;
    state = state.copyWith(
      isLoading: false,
      errorMessage: message,
    );
  }
}

final joinMeetingProvider =
    StateNotifierProvider.autoDispose<JoinMeetingNotifier, JoinMeetingState>(
  (ref) => JoinMeetingNotifier(),
);