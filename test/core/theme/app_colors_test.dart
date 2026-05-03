import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ecoquest/core/theme/app_colors.dart';

void main() {
  group('AppColors', () {
    test('primary == Color(0xFF006D37)', () {
      expect(AppColors.primary, equals(const Color(0xFF006D37)));
    });

    test('onPrimary == Color(0xFFFFFFFF)', () {
      expect(AppColors.onPrimary, equals(const Color(0xFFFFFFFF)));
    });

    test('primaryContainer == Color(0xFF2ECC71)', () {
      expect(AppColors.primaryContainer, equals(const Color(0xFF2ECC71)));
    });

    test('secondary == Color(0xFF944A00)', () {
      expect(AppColors.secondary, equals(const Color(0xFF944A00)));
    });

    test('background == Color(0xFFF7F9FF)', () {
      expect(AppColors.background, equals(const Color(0xFFF7F9FF)));
    });

    test('onBackground == Color(0xFF111D27)', () {
      expect(AppColors.onBackground, equals(const Color(0xFF111D27)));
    });

    test('error == Color(0xFFBA1A1A)', () {
      expect(AppColors.error, equals(const Color(0xFFBA1A1A)));
    });

    test('surface == Color(0xFFF7F9FF)', () {
      expect(AppColors.surface, equals(const Color(0xFFF7F9FF)));
    });

    test('surfaceContainerLowest == Color(0xFFFFFFFF)', () {
      expect(AppColors.surfaceContainerLowest, equals(const Color(0xFFFFFFFF)));
    });

    test('inversePrimary == Color(0xFF4AE183)', () {
      expect(AppColors.inversePrimary, equals(const Color(0xFF4AE183)));
    });

    test('shadowAmbient has correct alpha (0x0D)', () {
      expect(AppColors.shadowAmbient.a, closeTo(0x0D / 255, 0.01));
    });
  });
}
