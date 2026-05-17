import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../domain/repositories/raid_repository.dart';

class RaidProvider extends ChangeNotifier {
  /// Initializes the RaidProvider with a repository instance.
  ///
  /// Sets up real-time listeners for raid participants and initializes
  /// the countdown timer for the raid end time.
  RaidProvider(this._repository) {
    _init();
  }

  final RaidRepository _repository;
  bool _isJoining = false;
  List<String> _participants = <String>[];

  /// Whether a join raid operation is currently in progress.
  bool get isJoining => _isJoining;

  /// List of participant user IDs currently in the raid.
  List<String> get participants => _participants;

  DateTime? _endTime;

  /// The remaining time until the raid ends.
  /// Updates every 100ms and stops at zero.
  Duration _timeLeft = const Duration(hours: 1);
  Duration get timeLeft => _timeLeft;

  Timer? _timer;

  /// Initializes real-time listeners and countdown timer.
  ///
  /// - Subscribes to participant stream updates from the repository
  /// - Fetches the initial raid end time
  /// - Starts a periodic timer that updates every 100ms to calculate time remaining
  Future<void> _init() async {
    _repository.participantsStream.listen((List<String> event) {
      _participants = event;
      notifyListeners();
    });

    _endTime = await _repository.fetchEndTime();

    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_endTime != null) {
        final Duration diff = _endTime!.difference(DateTime.now());
        if (diff.isNegative || diff == Duration.zero) {
          final DateTime nextEndTime = DateTime.now().add(
            const Duration(hours: 1),
          );
          _endTime = nextEndTime;
          _timeLeft = nextEndTime.difference(DateTime.now());
          unawaited(_repository.resetEndTime(nextEndTime));
        } else {
          _timeLeft = diff;
        }
      } else {
        _timeLeft = _timeLeft - const Duration(milliseconds: 100);
        if (_timeLeft.isNegative) _timeLeft = Duration.zero;
      }
      notifyListeners();
    });
  }

  /// Cleans up resources when the provider is disposed.
  ///
  /// Cancels the countdown timer to prevent memory leaks.
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Attempts to add a user to the raid and updates the UI state.
  ///
  /// Sets [_isJoining] to true during the operation and notifies listeners.
  /// Delegates to the repository for actual raid logic.
  ///
  /// Parameters:
  ///   - [userId]: The unique identifier of the user to add
  ///
  /// Returns:
  ///   - `true` if the user successfully joined
  ///   - `false` if the raid is full or an error occurred
  Future<bool> joinRaid(String userId) async {
    _isJoining = true;
    notifyListeners();

    final bool success = await _repository.joinRaid(userId);

    _isJoining = false;
    notifyListeners();
    return success;
  }

  /// Clears all participants from the raid.
  ///
  /// Delegates to the repository to remove all users from the raid.
  /// This is typically used for administrative reset operations.
  Future<void> clearRaidSlots() async {
    await _repository.clearRaidSlots();
  }

  /// Adds a dummy user to the raid for testing purposes.
  ///
  /// Delegates to the repository which generates a unique dummy user ID
  /// and attempts to add them to the raid.
  Future<void> addDummyUser() async {
    await _repository.addDummyUser();
  }
}
