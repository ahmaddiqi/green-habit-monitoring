import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest/core/constants/action_types.dart';

void main() {
  group('ActionType', () {
    test('bawaTumbler has xp == 10', () {
      expect(ActionType.bawaTumbler.xp, equals(10));
    });

    test('bawaTumbler.hasStreak == true', () {
      expect(ActionType.bawaTumbler.hasStreak, isTrue);
    });

    test('sampahOrganik.xp == 5', () {
      expect(ActionType.sampahOrganik.xp, equals(5));
    });

    test('matikanListrik.xp == 8', () {
      expect(ActionType.matikanListrik.xp, equals(8));
    });

    test('sampahOrganik.hasStreak == false', () {
      expect(ActionType.sampahOrganik.hasStreak, isFalse);
    });

    test('matikanListrik.hasStreak == false', () {
      expect(ActionType.matikanListrik.hasStreak, isFalse);
    });

    test('bawaTumbler.id == bawa_tumbler', () {
      expect(ActionType.bawaTumbler.id, equals('bawa_tumbler'));
    });

    test('sampahOrganik.id == sampah_organik', () {
      expect(ActionType.sampahOrganik.id, equals('sampah_organik'));
    });

    test('matikanListrik.id == matikan_listrik', () {
      expect(ActionType.matikanListrik.id, equals('matikan_listrik'));
    });
  });

  group('streakMilestoneBonuses', () {
    test('7-day streak bonus == 50', () {
      expect(streakMilestoneBonuses[7], equals(50));
    });

    test('30-day streak bonus == 200', () {
      expect(streakMilestoneBonuses[30], equals(200));
    });
  });
}
