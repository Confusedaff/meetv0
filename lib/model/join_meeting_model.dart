class JoinMeetingState {
  final bool isMicOff;
  final bool isCameraOff;
  final bool isLoading;
  final String? errorMessage;

  JoinMeetingState({
    required this.isMicOff,
    required this.isCameraOff,
    required this.isLoading,
    this.errorMessage,
  });

  factory JoinMeetingState.initial() {
    return JoinMeetingState(
      isMicOff: false,
      isCameraOff: false,
      isLoading: false,
      errorMessage: null,
    );
  }

  JoinMeetingState copyWith({
    bool? isMicOff,
    bool? isCameraOff,
    bool? isLoading,
    String? errorMessage,
  }) {
    return JoinMeetingState(
      isMicOff: isMicOff ?? this.isMicOff,
      isCameraOff: isCameraOff ?? this.isCameraOff,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}
