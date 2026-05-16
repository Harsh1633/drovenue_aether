import 'package:drovenue_aether/firebase_options.dart';
import 'package:drovenue_aether/view/aether_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'service/raid_service.dart';
import 'controllers/world_event_controller.dart';
import 'controllers/raid_controller.dart';
import 'controllers/chat_controller.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const AetherApp());
}

class AetherApp extends StatelessWidget {
  const AetherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Project Aether',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(useMaterial3: true),
      initialBinding: BindingsBuilder(() {
        final raidService = RaidService(
          firestore: FirebaseFirestore.instance,
        );
        Get.put(raidService);
        Get.put(WorldEventController());
        Get.put(RaidController(raidService: raidService));
        Get.put(ChatController());
      }),
      home: const AetherScreen(),
    );
  }
}