import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';

const String _emulatorHost = '10.0.2.2';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'fake-api-key-for-emulator',
      appId: '1:123456789:android:abcdef1234567890',
      messagingSenderId: '123456789',
      projectId: 'ecoquest-demo',
      storageBucket: 'ecoquest-demo.appspot.com',
    ),
  );
  if (kDebugMode) {
    try {
      await FirebaseAuth.instance.useAuthEmulator(_emulatorHost, 9099);
    } catch (_) {}
    await FirebaseAuth.instance.signInAnonymously();
  }
  runApp(const ProviderScope(child: EcoQuestApp()));
}
