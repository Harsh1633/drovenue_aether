// lib/controllers/world_event_controller.dart
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class WorldEventController extends GetxController {
  final RxInt remainingMs = 0.obs;
  final RxBool isActive = false.obs;

  late final Stream<DocumentSnapshot<Map<String, dynamic>>> _eventStream;
  Worker? _ticker;

  @override
  void onInit() {
    super.onInit();
    _listenToEvent();
  }

  void _listenToEvent() {
    _eventStream = FirebaseFirestore.instance
        .collection('events')
        .doc('world_boss')
        .snapshots();

    _eventStream.listen((snapshot) {
      if (!snapshot.exists) return;
      final data = snapshot.data()!;
      final endTime = (data['end_time'] as Timestamp).toDate();
      isActive.value = DateTime.now().isBefore(endTime);
      _startCountdown(endTime);
    });
  }

  void _startCountdown(DateTime endTime) {
    _ticker?.dispose();
    _ticker = ever(isActive, (_) {});

    // Update every 100ms for smooth display
    Stream.periodic(const Duration(milliseconds: 100)).listen((_) {
      final diff = endTime.difference(DateTime.now()).inMilliseconds;
      remainingMs.value = diff > 0 ? diff : 0;
      if (diff <= 0) isActive.value = false;
    });
  }

  String get formattedTime {
    final ms = remainingMs.value;
    final hours = ms ~/ 3600000;
    final minutes = (ms % 3600000) ~/ 60000;
    final seconds = (ms % 60000) ~/ 1000;
    final centiseconds = (ms % 1000) ~/ 10;
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}.'
        '${centiseconds.toString().padLeft(2, '0')}';
  }

  @override
  void onClose() {
    _ticker?.dispose();
    super.onClose();
  }
}