import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // ── Display — Outfit font (brand headings) ────────────────────────────────
  static TextStyle get displayLarge => TextStyle(
      fontSize: 40.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.primary,
      fontFamily: 'Outfit',
      letterSpacing: -0.8);

  static TextStyle get displayMedium => TextStyle(
      fontSize: 32.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      fontFamily: 'Outfit',
      letterSpacing: -0.5);

  // ── Headlines — Outfit font ───────────────────────────────────────────────
  static TextStyle get h1 => TextStyle(
      fontSize: 28.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      fontFamily: 'Outfit',
      letterSpacing: -0.4);

  static TextStyle get h2 => TextStyle(
      fontSize: 22.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      fontFamily: 'Outfit',
      letterSpacing: -0.3);

  static TextStyle get h3 => TextStyle(
      fontSize: 18.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      fontFamily: 'Outfit');

  // ── Body — Manrope font ───────────────────────────────────────────────────
  static TextStyle get bodyLarge => TextStyle(
      fontSize: 16.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      fontFamily: 'Manrope',
      height: 1.6);

  static TextStyle get bodyMedium => TextStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textPrimary,
      fontFamily: 'Manrope',
      height: 1.5);

  static TextStyle get bodySmall => TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      fontFamily: 'Manrope');

  // ── Labels — Manrope font ─────────────────────────────────────────────────
  static TextStyle get labelLarge => TextStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textPrimary,
      fontFamily: 'Manrope',
      letterSpacing: 0.1);

  static TextStyle get labelMedium => TextStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.textSecondary,
      fontFamily: 'Manrope',
      letterSpacing: 0.1);

  static TextStyle get labelSmall => TextStyle(
      fontSize: 10.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.textHint,
      fontFamily: 'Manrope',
      letterSpacing: 1.5);

  // ── Semantic styles ───────────────────────────────────────────────────────
  static TextStyle get price => TextStyle(
      fontSize: 16.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.priceColor,
      fontFamily: 'Manrope');

  static TextStyle get priceSmall => TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.priceColor,
      fontFamily: 'Manrope');

  static TextStyle get priceLarge => TextStyle(
      fontSize: 22.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.priceColor,
      fontFamily: 'Manrope');

  static TextStyle get priceStrike => TextStyle(
      fontSize: 12.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textHint,
      decoration: TextDecoration.lineThrough,
      fontFamily: 'Manrope');

  static TextStyle get button => TextStyle(
      fontSize: 15.sp,
      fontWeight: FontWeight.w600,
      color: AppColors.white,
      fontFamily: 'Manrope',
      letterSpacing: 0.2);

  static TextStyle get hint => TextStyle(
      fontSize: 14.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textHint,
      fontFamily: 'Manrope');

  static TextStyle get caption => TextStyle(
      fontSize: 11.sp,
      fontWeight: FontWeight.w400,
      color: AppColors.textSecondary,
      fontFamily: 'Manrope');

  static TextStyle get badge => TextStyle(
      fontSize: 10.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.white,
      fontFamily: 'Manrope');

  // Section label — uppercase small tracking (for profile sections etc.)
  static TextStyle get sectionLabel => TextStyle(
      fontSize: 10.sp,
      fontWeight: FontWeight.w700,
      color: AppColors.textHint,
      fontFamily: 'Manrope',
      letterSpacing: 1.8);

  // Legacy compat
  static TextStyle? get priceStrikethrough => priceStrike;
}
