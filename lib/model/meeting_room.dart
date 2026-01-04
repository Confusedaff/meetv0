class MeetingRoomState {
  final String elapsedTime;

  MeetingRoomState({required this.elapsedTime});

  // creates a copy of the state with updated values
  MeetingRoomState copyWith({String? elapsedTime}) {
    return MeetingRoomState(
      elapsedTime: elapsedTime ?? this.elapsedTime,
    );
  }
}