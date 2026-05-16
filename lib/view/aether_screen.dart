// lib/screens/aether_screen.dart
import 'package:drovenue_aether/controllers/raid_controller.dart';
import 'package:drovenue_aether/controllers/world_event_controller.dart';
import 'package:drovenue_aether/controllers/chat_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class AetherScreen extends StatelessWidget {
  const AetherScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final worldCtrl = Get.find<WorldEventController>();
    final raidCtrl = Get.find<RaidController>();
    final chatCtrl = Get.find<ChatController>();
    final chatInput = TextEditingController();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        title: const Text(
          'Project Aether',
          style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.w300),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── 1. GLOBAL PULSE ─────────────────────────────────────
          _SectionCard(
            label: 'WORLD BOSS',
            child: Obx(() => Column(
              children: [
                Text(
                  worldCtrl.formattedTime,
                  style: const TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.w200,
                    letterSpacing: 4,
                    fontFeatures: [FontFeature.tabularFigures()],
                    color: Color(0xFFE8593C),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  worldCtrl.isActive.value ? 'SPAWNING IN' : 'EVENT ENDED',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 3,
                    color: Colors.white.withOpacity(0.4),
                  ),
                ),
              ],
            )),
          ),

          const SizedBox(height: 16),

          // ── 2. GEO-RAID ──────────────────────────────────────────
          _SectionCard(
            label: 'DRAGON RAID',
            child: Obx(() {
              final filled = raidCtrl.slotsFilled.value;
              final max = raidCtrl.maxSlots.value;
              final progress = max > 0 ? filled / max : 0.0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '$filled / $max slots filled',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.6),
                          fontSize: 13,
                        ),
                      ),
                      if (raidCtrl.hasJoined.value)
                        const _Badge(label: 'JOINED', color: Color(0xFF1D9E75)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: Colors.white12,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        filled >= max
                            ? const Color(0xFFE24B4A)
                            : const Color(0xFF1D9E75),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: raidCtrl.hasJoined.value ||
                          raidCtrl.slotsFilled.value >=
                              raidCtrl.maxSlots.value
                          ? null
                          : () => raidCtrl.joinRaid('current_user_id'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF533AB7),
                        disabledBackgroundColor: Colors.white12,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Obx(() => raidCtrl.isJoining.value
                          ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : Text(
                        raidCtrl.hasJoined.value
                            ? 'YOU ARE IN'
                            : filled >= max
                            ? 'RAID FULL'
                            : 'JOIN RAID',
                        style: const TextStyle(letterSpacing: 2),
                      )),
                    ),
                  ),
                ],
              );
            }),
          ),

          const SizedBox(height: 16),

          // ── 3. ENGAGEMENT CHAT ───────────────────────────────────
          _SectionCard(
            label: 'GLOBAL CHAT',
            child: Column(
              children: [
                SizedBox(
                  height: 280,
                  child: Obx(() => ListView.builder(
                    itemCount: chatCtrl.messages.length,
                    itemBuilder: (context, index) {
                      final msg = chatCtrl.messages[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${msg.userId}: ',
                              style: const TextStyle(
                                color: Color(0xFF7F77DD),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                msg.text,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  )),
                ),
                const Divider(color: Colors.white12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: chatInput,
                        style: const TextStyle(fontSize: 13),
                        decoration: const InputDecoration(
                          hintText: 'Say something...',
                          hintStyle: TextStyle(color: Colors.white24),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (text) {
                          chatCtrl.sendMessage(
                            userId: 'current_user_id',
                            text: text,
                          );
                          chatInput.clear();
                        },
                      ),
                    ),
                    Obx(() => IconButton(
                      icon: chatCtrl.isSending.value
                          ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                          : const Icon(Icons.send, size: 18),
                      onPressed: chatCtrl.isSending.value
                          ? null
                          : () {
                        chatCtrl.sendMessage(
                          userId: 'current_user_id',
                          text: chatInput.text,
                        );
                        chatInput.clear();
                      },
                    )),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Shared UI components ────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String label;
  final Widget child;
  const _SectionCard({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF111118),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              letterSpacing: 3,
              color: Colors.white.withOpacity(0.3),
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, color: color, letterSpacing: 2),
      ),
    );
  }
}