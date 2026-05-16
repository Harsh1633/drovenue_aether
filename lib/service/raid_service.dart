import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:synchronized/synchronized.dart';

class RaidService {
  final FirebaseFirestore firestore;
  static final Lock _lock = Lock();

  RaidService({required this.firestore});

  Future<bool> joinRaid({required String userId}) async {
    return _lock.synchronized(() async {
      final eventRef = firestore
          .collection('events')
          .doc('dragon_raid');

      final snapshot = await eventRef.get();
      if (!snapshot.exists) return false;

      final data = snapshot.data()!;
      final slotsFilled = (data['slots_filled'] as num).toInt();
      final maxSlots = (data['max_slots'] as num).toInt();

      if (slotsFilled >= maxSlots) return false;

      await eventRef.update({
        'slots_filled': slotsFilled + 1,
      });

      return true;
    });
  }
}