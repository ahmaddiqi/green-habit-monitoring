import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest/data/seed/seed_definitions.dart';
import 'package:ecoquest/core/constants/action_types.dart';

void main() {
  group('Action logs — date_key format validation', () {
    test('all date_key values are in yyyy-MM-dd format', () {
      final dateKeyRegex = RegExp(r'^\d{4}-\d{2}-\d{2}$');
      for (final log in seedActionLogs) {
        final dateKey = log['date_key'] as String;
        expect(
          dateKeyRegex.hasMatch(dateKey),
          isTrue,
          reason: 'Invalid date_key format: $dateKey',
        );
      }
    });

    test('date_key values represent valid calendar dates', () {
      for (final log in seedActionLogs) {
        final dateKey = log['date_key'] as String;
        expect(
          () => DateTime.parse(dateKey),
          returnsNormally,
          reason: 'date_key is not a parseable date: $dateKey',
        );
      }
    });
  });

  group('Action logs — xp_earned matches ActionType', () {
    const validXpValues = {10, 5, 8};

    test('all xp_earned values match known ActionType XP values', () {
      for (final log in seedActionLogs) {
        final xpEarned = log['xp_earned'] as int;
        expect(
          validXpValues.contains(xpEarned),
          isTrue,
          reason:
              'xp_earned=$xpEarned is not a valid ActionType XP (10, 5, or 8)',
        );
      }
    });

    test('bawa_tumbler logs have xp_earned == 10', () {
      final tumblerLogs = seedActionLogs.where(
        (l) => l['action_type'] == ActionType.bawaTumbler.id,
      );
      for (final log in tumblerLogs) {
        expect(log['xp_earned'], equals(ActionType.bawaTumbler.xp));
      }
    });

    test('sampah_organik logs have xp_earned == 5', () {
      final organikLogs = seedActionLogs.where(
        (l) => l['action_type'] == ActionType.sampahOrganik.id,
      );
      for (final log in organikLogs) {
        expect(log['xp_earned'], equals(ActionType.sampahOrganik.xp));
      }
    });

    test('matikan_listrik logs have xp_earned == 8', () {
      final listrikLogs = seedActionLogs.where(
        (l) => l['action_type'] == ActionType.matikanListrik.id,
      );
      for (final log in listrikLogs) {
        expect(log['xp_earned'], equals(ActionType.matikanListrik.xp));
      }
    });
  });

  group('Action logs — required fields', () {
    test('all logs have required fields', () {
      for (final log in seedActionLogs) {
        expect(log['student_id'], isA<String>());
        expect(log['uid_nfc'], isA<String>());
        expect(log['action_type'], isA<String>());
        expect(log['xp_earned'], isA<int>());
        expect(log['date_key'], isA<String>());
        expect(log['teacher_id'], isA<String>());
        expect(log['status'], equals('success'));
      }
    });

    test('all action_type values are valid ActionType ids', () {
      final validIds = ActionType.values.map((e) => e.id).toSet();
      for (final log in seedActionLogs) {
        final actionType = log['action_type'] as String;
        expect(
          validIds.contains(actionType),
          isTrue,
          reason: 'Invalid action_type: $actionType',
        );
      }
    });
  });
}
