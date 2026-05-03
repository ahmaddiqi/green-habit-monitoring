import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

class AppText {
  AppText._();

  static TextStyle h1({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.02 * 40,
        color: color ?? AppColors.onBackground,
      );

  static TextStyle h2({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.01 * 32,
        color: color ?? AppColors.onBackground,
      );

  static TextStyle h3({Color? color}) => GoogleFonts.plusJakartaSans(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.3,
        color: color ?? AppColors.onBackground,
      );

  static TextStyle bodyLg({Color? color}) => GoogleFonts.lexend(
        fontSize: 18,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color ?? AppColors.onBackground,
      );

  static TextStyle bodyMd({Color? color}) => GoogleFonts.lexend(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.6,
        color: color ?? AppColors.onBackground,
      );

  static TextStyle bodySm({Color? color}) => GoogleFonts.lexend(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: color ?? AppColors.onBackground,
      );

  static TextStyle labelCaps({Color? color}) => GoogleFonts.lexend(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.0,
        letterSpacing: 0.05 * 12,
        color: color ?? AppColors.onBackground,
      );
}
