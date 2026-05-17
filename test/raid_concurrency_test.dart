// ignore_for_file: always_specify_types, prefer_final_locals, avoid_dynamic_calls
import 'package:flutter_test/flutter_test.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';

// 💡 HEALING ACTION: If you see an error here, you must implement
// a `RaidRepositoryImpl` class with a `joinRaid(String userId)` 
// method in your lib folder, and import it here.
import 'package:aether_project/data/repositories/raid_repository_impl.dart';

void main() {
  group('Aether Raid Concurrency Integrity', () {
    late FakeFirebaseFirestore fakeFirestore;
    late RaidRepositoryImpl raidService;

    setUp(() async {
      fakeFirestore = FakeFirebaseFirestore();
      
      try {
        raidService = RaidRepositoryImpl(firestore: fakeFirestore);
      } catch (e) {
        fail('💡 HEALING ACTION: Your RaidService must accept a firestore instance via constructor injection for testing.');
      }
      
      await fakeFirestore.collection('events').doc('dragon_raid').set({
        'participants': [],
        'max_slots': 15,
      });
    });

    test('Thundering Herd: 50 simultaneous join requests must strictly cap at 15', () async {
      List<Future<bool>> joinRequests = [];
      
      for (int i = 0; i < 50; i++) {
        try {
          joinRequests.add(raidService.joinRaid('user_$i'));
        } catch (e) {
          fail('💡 HEALING ACTION: joinRaid() crashed. Ensure it accepts a userId and returns a Future<bool>. Error: $e');
        }
      }

      final results = await Future.wait(joinRequests);
      final successfulJoins = results.where((result) => result == true).length;
      
      final snapshot = await fakeFirestore.collection('events').doc('dragon_raid').get();
      final List<dynamic> slotsFilled = snapshot.data()?['participants'] ?? [];

      expect(successfulJoins, 15, reason: '💡 HEALING ACTION: Exactly 15 requests should report success (return true) to the client. The rest must gracefully return false.');
      expect(slotsFilled.length, 15, reason: '💡 HEALING ACTION: The database must record exactly 15 filled slots. If this is higher, your code suffers from a race condition. Use Transactions.');
    });
  });
}
