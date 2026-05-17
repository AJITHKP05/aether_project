import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/repositories/raid_repository.dart';

class RaidRepositoryImpl implements RaidRepository {
  RaidRepositoryImpl({required this.firestore});

  final FirebaseFirestore firestore;
  bool _isLocked = false;
  final List<Completer<void>> _queue = <Completer<void>>[];

  Future<void> _acquire() async {
    if (!_isLocked) {
      _isLocked = true;
      return;
    }
    final Completer<void> c = Completer<void>();
    _queue.add(c);
    await c.future;
  }

  void _release() {
    if (_queue.isNotEmpty) {
      _queue.removeAt(0).complete();
    } else {
      _isLocked = false;
    }
  }

  /// Attempts to add a user to the dragon raid event.
  ///
  /// Uses Firestore transactions to ensure atomicity and prevent race conditions
  /// across all users and devices. The transaction is retried automatically if
  /// concurrent modifications are detected.
  ///
  /// Parameters:
  ///   - [userId]: The unique identifier of the user joining the raid
  ///
  /// Returns:
  ///   - `true` if the user successfully joined
  ///   - `false` if the raid is full, the user already joined, or an error occurred
  @override
  Future<bool> joinRaid(String userId) async {
    await _acquire();
    final DocumentReference<Map<String, dynamic>> docRef = firestore
        .collection('events')
        .doc('dragon_raid');
    try {
      return await firestore.runTransaction<bool>((
        Transaction transaction,
      ) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(docRef);

        if (!snapshot.exists) {
          transaction.set(docRef, <String, dynamic>{
            'participants': <String>[userId],
            'max_slots': 15,
            'endTime': FieldValue.serverTimestamp(),
          });
          return true;
        }

        final List<dynamic> rawParticipants =
            (snapshot.data()?['participants'] as List<dynamic>?) ?? <dynamic>[];
        final List<String> participants = List<String>.from(rawParticipants);
        final int maxSlots = (snapshot.data()?['max_slots'] as int?) ?? 15;

        if (participants.length >= maxSlots || participants.contains(userId)) {
          return false;
        }

        participants.add(userId);

        transaction.update(docRef, <String, Object?>{
          'participants': participants,
        });

        return true;
      });
    } catch (_) {
      return false;
    } finally {
      _release();
    }
  }

  /// Clears all participants from the dragon raid event.
  ///
  /// This method removes all users from the raid by resetting the participants list to empty.
  /// Typically used for administrative purposes or when resetting the raid.
  @override
  Future<void> clearRaidSlots() async {
    await firestore.collection('events').doc('dragon_raid').update(
      <String, Object?>{'participants': <String>[], 'slots_filled': 0},
    );
  }

  /// Adds a dummy user to the raid for testing purposes.
  ///
  /// Generates a unique dummy user ID based on the current timestamp and attempts
  /// to add them to the raid. Useful for testing and development.
  @override
  Future<void> addDummyUser() async {
    await joinRaid("dummy_${DateTime.now().millisecondsSinceEpoch}");
  }

  /// Updates the raid end time value in Firestore.
  ///
  /// This method sets a new future end time for the raid event, allowing the
  /// countdown to reset globally when the timer reaches zero.
  @override
  Future<void> resetEndTime(DateTime nextEndTime) async {
    await firestore.collection('events').doc('dragon_raid').set(
      <String, Object?>{'endTime': Timestamp.fromDate(nextEndTime)},
      SetOptions(merge: true),
    );
  }

  /// Provides a real-time stream of raid participants.
  ///
  /// Returns a stream that emits the list of participant user IDs whenever
  /// the raid participants change in Firestore. Listeners can use this to
  /// display live updates of who has joined the raid.
  @override
  Stream<List<String>> get participantsStream {
    return firestore.collection('events').doc('dragon_raid').snapshots().map((
      DocumentSnapshot<Map<String, dynamic>> snap,
    ) {
      final List<dynamic> participants =
          (snap.data()?['participants'] as List<dynamic>?) ?? <dynamic>[];
      return participants.map((dynamic e) => e.toString()).toList();
    });
  }

  /// Fetches or initializes the raid end time.
  ///
  /// Retrieves the scheduled end time for the dragon raid from Firestore.
  /// If the raid document doesn't exist, it creates one with an end time
  /// set to 1 hour from the current time.
  ///
  /// Returns:
  ///   - A [DateTime] representing when the raid ends
  ///   - `null` if an error occurs while fetching the end time
  @override
  Future<DateTime?> fetchEndTime() async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> snap = await firestore
          .collection('events')
          .doc('dragon_raid')
          .get();
      if (!snap.exists) {
        // Initialize if doesn't exist
        final DateTime target = DateTime.now().add(const Duration(hours: 1));
        await snap.reference.set(<String, dynamic>{
          'endTime': Timestamp.fromDate(target),
        }, SetOptions(merge: true));
        return target;
      }
      final Timestamp? timestamp = snap.data()?['endTime'] as Timestamp?;
      return timestamp?.toDate();
    } catch (_) {
      return null;
    }
  }
}
