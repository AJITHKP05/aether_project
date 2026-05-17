/// Represents the current state of the dragon raid event.
///
/// This model manages all data related to the raid including participant list,
/// remaining time, and join operation state. Provides helper methods to query
/// raid status and create immutable copies.
class RaidData {
  /// List of user IDs currently participating in the raid.
  final List<String> participants;

  /// The remaining time until the raid ends.
  final Duration timeLeft;

  /// Indicates whether a join operation is currently in progress.
  final bool isJoining;

  RaidData({
    required this.participants,
    required this.timeLeft,
    required this.isJoining,
  });

  /// Checks if the raid has reached maximum capacity (15 participants).
  ///
  /// Returns:
  ///   - `true` if the raid is at full capacity
  ///   - `false` otherwise
  bool get isFull => participants.length >= 15;

  /// Checks if a specific user has already joined the raid.
  ///
  /// Parameters:
  ///   - [username]: The username to check
  ///
  /// Returns:
  ///   - `true` if the user is in the participants list
  ///   - `false` otherwise
  bool hasJoined(String username) => participants.contains(username);

  /// Returns the number of available raid slots remaining.
  ///
  /// Returns:
  ///   The count of empty slots (max 15 - current participants)
  int get availableSlots => 15 - participants.length;

  /// Creates a copy of this RaidData with specified fields updated.
  ///
  /// Used to create a new instance with some fields changed while keeping
  /// other fields unchanged. This follows the immutable data pattern.
  ///
  /// Parameters:
  ///   - [participants]: Optional new participants list
  ///   - [timeLeft]: Optional new remaining time
  ///   - [isJoining]: Optional new join operation state
  ///
  /// Returns:
  ///   A new RaidData instance with updated fields
  RaidData copyWith({
    List<String>? participants,
    Duration? timeLeft,
    bool? isJoining,
  }) {
    return RaidData(
      participants: participants ?? this.participants,
      timeLeft: timeLeft ?? this.timeLeft,
      isJoining: isJoining ?? this.isJoining,
    );
  }
}
