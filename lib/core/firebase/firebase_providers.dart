import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Android emulator reaches host machine via 10.0.2.2, not localhost
const String _emulatorHost = '10.0.2.2';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  final instance = FirebaseFirestore.instance;
  if (kDebugMode) {
    try {
      instance.useFirestoreEmulator(_emulatorHost, 8080);
    } catch (_) {}
  }
  return instance;
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  final instance = FirebaseAuth.instance;
  if (kDebugMode) {
    try {
      instance.useAuthEmulator(_emulatorHost, 9099);
    } catch (_) {}
  }
  return instance;
});

final currentUserProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.authStateChanges();
});
