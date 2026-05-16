// lib/controllers/raid_controller.dart
import 'package:drovenue_aether/service/raid_service.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';


class RaidController extends GetxController {
  final RaidService raidService;

  RaidController({required this.raidService});

  final RxInt slotsFilled = 0.obs;
  final RxInt maxSlots = 15.obs;
  final RxBool isJoining = false.obs;
  final RxBool hasJoined = false.obs;

  @override
  void onInit() {
    super.onInit();
    _listenToSlots();
  }

  void _listenToSlots() {
    FirebaseFirestore.instance
        .collection('events')
        .doc('dragon_raid')
        .snapshots()
        .listen((snapshot) {
      if (!snapshot.exists) return;
      final data = snapshot.data()!;
      slotsFilled.value = (data['slots_filled'] as num).toInt();
      maxSlots.value = (data['max_slots'] as num).toInt();
    });
  }

  Future<void> joinRaid(String userId) async {
    if (isJoining.value || hasJoined.value) return;
    isJoining.value = true;

    final success = await raidService.joinRaid(userId: userId);

    isJoining.value = false;
    if (success) hasJoined.value = true;

    Get.snackbar(
      success ? 'Raid Joined!' : 'Raid Full',
      success
          ? 'You are in the Dragon Raid.'
          : 'All 15 slots are taken. Try next time.',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}