import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

class RaidService {
  RaidService({required this.firestore});

  final FirebaseFirestore firestore;
  bool _isLocked = false;
  final List<Completer<void>> _queue = <Completer<void>>[];

  Future<void> _acquire() async {
    if (!_isLocked) {
      _isLocked = true;
      return;
    }
    final Completer<void> completer = Completer<void>();
    _queue.add(completer);
    await completer.future;
  }

  void _release() {
    if (_queue.isNotEmpty) {
      _queue.removeAt(0).complete();
    } else {
      _isLocked = false;
    }
  }

  Future<bool> joinRaid({required String userId}) async {
    await _acquire();
    try {
      final DocumentReference<Map<String, dynamic>> docRef = firestore
          .collection('events')
          .doc('dragon_raid');
      return await firestore.runTransaction<bool>((
        Transaction transaction,
      ) async {
        final DocumentSnapshot<Map<String, dynamic>> snapshot =
            await transaction.get(docRef);
        if (!snapshot.exists) {
          return false;
        }

        final int slotsFilled = (snapshot.data()?['slots_filled'] as int?) ?? 0;
        final int maxSlots = (snapshot.data()?['max_slots'] as int?) ?? 15000;

        if (slotsFilled >= maxSlots) {
          return false;
        }

        transaction.update(docRef, <String, Object?>{
          'slots_filled': FieldValue.increment(1),
        });

        return true;
      });
    } on FirebaseException catch (_) {
      return false;
    } catch (_) {
      return false;
    } finally {
      _release();
    }
  }
}

// @AETHER: Used runTransaction with FieldValue.increment to guarantee atomic integrity against race conditions.
