import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final firestoreProvider = Provider<FirebaseFirestore>((ref) {
  final instance = FirebaseFirestore.instance;
  if (kDebugMode) {
    try {
      instance.useFirestoreEmulator('localhost', 8080);
    } catch (_) {
      // Already connected to emulator
    }
  }
  return instance;
});

final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  final instance = FirebaseAuth.instance;
  if (kDebugMode) {
    try {
      instance.useAuthEmulator('localhost', 9099);
    } catch (_) {
      // Already connected to emulator
    }
  }
  return instance;
});

final currentUserProvider = StreamProvider<User?>((ref) {
  final auth = ref.watch(firebaseAuthProvider);
  return auth.authStateChanges();
});
