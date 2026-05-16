// lib/controllers/chat_controller.dart
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  final String userId;
  final String text;
  final DateTime timestamp;

  ChatMessage({
    required this.userId,
    required this.text,
    required this.timestamp,
  });

  factory ChatMessage.fromFirestore(Map<String, dynamic> data) {
    return ChatMessage(
      userId: data['user_id'] as String,
      text: data['text'] as String,
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }
}

class ChatController extends GetxController {
  final RxList<ChatMessage> messages = <ChatMessage>[].obs;
  final RxBool isSending = false.obs;

  // Shard key rotates across 10 shards to distribute writes
  // This avoids a single "hotspot" document under high write load
  int get _shard => DateTime.now().millisecondsSinceEpoch % 10;

  @override
  void onInit() {
    super.onInit();
    _listenToChat();
  }

  void _listenToChat() {
    // Limit to 50 most recent messages — critical for cost control
    // With 10k users, a limit(50) query costs 50 reads per snapshot,
    // not 10k × all messages. Use a composite index on (shard, timestamp).
    FirebaseFirestore.instance
        .collection('chat_messages')
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .listen((snapshot) {
      messages.value = snapshot.docs
          .map((doc) => ChatMessage.fromFirestore(
        doc.data(),
      ))
          .toList()
          .reversed
          .toList();
    });
  }

  Future<void> sendMessage({
    required String userId,
    required String text,
  }) async {
    if (text.trim().isEmpty || isSending.value) return;
    isSending.value = true;

    try {
      await FirebaseFirestore.instance.collection('chat_messages').add({
        'user_id': userId,
        'text': text.trim(),
        'timestamp': FieldValue.serverTimestamp(),
        'shard': _shard, // distribute writes across 10 shards
      });
    } on FirebaseException catch (e) {
      Get.snackbar('Error', 'Failed to send: ${e.message}');
    } finally {
      isSending.value = false;
    }
  }
}