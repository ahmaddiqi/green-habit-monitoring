// ignore_for_file: avoid_print
// Seed script for Firebase Emulator.
// Uses REST API directly — no Flutter platform bindings required.
// Run with: dart run scripts/seed_data.dart
//
// Requires the Firebase Emulator to be running:
//   firebase emulators:start

import 'dart:convert';
import 'dart:io';

// Seed data is imported from the definitions file so the same data
// is used by tests and this I/O script.
import 'package:ecoquest/data/seed/seed_definitions.dart';

const String _projectId = 'ecoquest-demo';
const String _firestoreHost = 'http://localhost:8080';
const String _authHost = 'http://localhost:9099';

// ---------------------------------------------------------------------------
// HTTP helpers
// ---------------------------------------------------------------------------

Future<Map<String, dynamic>> _post(
  String url,
  Map<String, dynamic> body, {
  String? bearerToken,
}) async {
  final client = HttpClient();
  try {
    final request = await client.postUrl(Uri.parse(url));
    request.headers.set('Content-Type', 'application/json');
    if (bearerToken != null) {
      request.headers.set('Authorization', 'Bearer $bearerToken');
    }
    request.write(jsonEncode(body));
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    if (response.statusCode >= 400) {
      throw HttpException(
        'POST $url → ${response.statusCode}: $responseBody',
      );
    }
    return jsonDecode(responseBody) as Map<String, dynamic>;
  } finally {
    client.close();
  }
}

// ---------------------------------------------------------------------------
// Firestore REST helpers
// The emulator exposes the same Firestore REST API as production.
// ---------------------------------------------------------------------------

String _firestoreBase() =>
    '$_firestoreHost/v1/projects/$_projectId/databases/(default)/documents';

/// Converts a plain Dart map into a Firestore REST document value map.
Map<String, dynamic> _toFirestoreDocument(Map<String, dynamic> data) {
  final fields = <String, dynamic>{};
  for (final entry in data.entries) {
    fields[entry.key] = _toFirestoreValue(entry.value);
  }
  return {'fields': fields};
}

Map<String, dynamic> _toFirestoreValue(dynamic value) {
  if (value == null) {
    return {'nullValue': null};
  } else if (value is bool) {
    return {'booleanValue': value};
  } else if (value is int) {
    return {'integerValue': value.toString()};
  } else if (value is double) {
    return {'doubleValue': value};
  } else if (value is String) {
    return {'stringValue': value};
  } else if (value is DateTime) {
    return {'timestampValue': value.toUtc().toIso8601String()};
  } else if (value is List) {
    return {
      'arrayValue': {
        'values': value.map(_toFirestoreValue).toList(),
      },
    };
  } else if (value is Map<String, dynamic>) {
    return {
      'mapValue': {
        'fields': value.map(
          (k, v) => MapEntry(k, _toFirestoreValue(v)),
        ),
      },
    };
  }
  throw ArgumentError('Unsupported type for Firestore: ${value.runtimeType}');
}

Future<void> _writeDocument(
  String collection,
  String docId,
  Map<String, dynamic> data,
) async {
  final url = '${_firestoreBase()}/$collection/$docId';
  final client = HttpClient();
  try {
    final request = await client.patchUrl(Uri.parse(url));
    request.headers.set('Content-Type', 'application/json');
    // 'Bearer owner' is the Firestore emulator bypass token — bypasses security
    // rules so the seed script can write arbitrary documents regardless of auth.
    // This only works against the local emulator, not production Firestore.
    request.headers.set('Authorization', 'Bearer owner');
    request.write(jsonEncode(_toFirestoreDocument(data)));
    final response = await request.close();
    final responseBody = await response.transform(utf8.decoder).join();
    if (response.statusCode >= 400) {
      throw HttpException(
        'PATCH $url → ${response.statusCode}: $responseBody',
      );
    }
  } finally {
    client.close();
  }
}

// ---------------------------------------------------------------------------
// Auth emulator helpers
// ---------------------------------------------------------------------------

Future<String> _createAuthUser(String email, String password) async {
  final url =
      '$_authHost/identitytoolkit.googleapis.com/v1/accounts:signUp?key=fake-api-key';
  final result = await _post(url, {
    'email': email,
    'password': password,
    'returnSecureToken': true,
  });
  return result['localId'] as String;
}

// ---------------------------------------------------------------------------
// Seed helpers
// ---------------------------------------------------------------------------

/// Builds a DateTime for a given dateKey at midday UTC.
DateTime _dateFromKey(String dateKey) {
  final parts = dateKey.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
    12,
  );
}

/// Strips internal-only keys before writing to Firestore.
Map<String, dynamic> _studentFirestoreData(Map<String, dynamic> s) {
  return {
    'uid_nfc': s['uid_nfc'],
    'nama': s['nama'],
    'kelas': s['kelas'],
    'role': s['role'],
    'total_xp': s['total_xp'],
    'level': s['level'],
    'streak_tumbler': s['streak_tumbler'],
    'streak_last_date': s['streak_last_date'],
    'photo_url': s['photo_url'],
    'is_active': s['is_active'],
  };
}

// ---------------------------------------------------------------------------
// Main
// ---------------------------------------------------------------------------

Future<void> main() async {
  print('EcoQuest seed script — targeting emulator at $_firestoreHost');
  print('Project: $_projectId');
  print('');

  // --- Teachers ---
  print('Creating ${seedTeachers.length} teacher Auth accounts + Firestore docs...');
  for (final teacher in seedTeachers) {
    final email = teacher['email'] as String;
    final password = teacher['password'] as String;
    final id = teacher['id'] as String;

    String uid;
    try {
      uid = await _createAuthUser(email, password);
      print('  Auth created: $email → uid=$uid');
    } on HttpException catch (e) {
      if (e.message.contains('EMAIL_EXISTS')) {
        print('  Auth already exists: $email (skipping)');
        uid = id;
      } else {
        rethrow;
      }
    }

    final firestoreData = _studentFirestoreData(teacher);
    await _writeDocument('students', uid, firestoreData);
    print('  Firestore doc written: students/$uid');
  }

  // --- Students ---
  print('');
  print('Writing ${seedStudents.length} student Firestore docs...');
  for (final student in seedStudents) {
    final id = student['id'] as String;
    final firestoreData = _studentFirestoreData(student);
    await _writeDocument('students', id, firestoreData);
    print('  students/$id (${student['nama']}, ${student['kelas']})');
  }

  // --- Action logs ---
  print('');
  print('Writing ${seedActionLogs.length} action log docs...');
  for (final log in seedActionLogs) {
    final id = log['id'] as String;
    final dateKey = log['date_key'] as String;
    final timestamp = _dateFromKey(dateKey);
    final data = {
      'student_id': log['student_id'],
      'uid_nfc': log['uid_nfc'],
      'action_type': log['action_type'],
      'xp_earned': log['xp_earned'],
      'timestamp': timestamp,
      'teacher_id': log['teacher_id'],
      'date_key': dateKey,
      'status': log['status'],
    };
    await _writeDocument('action_logs', id, data);
    print('  action_logs/$id (${log['student_id']}, ${log['action_type']}, $dateKey)');
  }

  print('');
  print('Seed complete.');
  print('  Teachers: ${seedTeachers.length}');
  print('  Students: ${seedStudents.length}');
  print('  Action logs: ${seedActionLogs.length}');
}
