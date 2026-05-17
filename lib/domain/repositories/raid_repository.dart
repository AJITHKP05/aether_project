abstract class RaidRepository {
  Future<bool> joinRaid(String userId);
  Future<void> clearRaidSlots();
  Future<void> addDummyUser();
  Stream<List<String>> get participantsStream;
  Future<DateTime?> fetchEndTime();
  Future<void> resetEndTime(DateTime nextEndTime);
}
