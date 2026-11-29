import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // ── Primary (Deep Navy) ───────────────────────────────────────────────────
  static const Color primary        = Color(0xFF1A1A2E); // deep navy
  static const Color primaryLight   = Color(0xFF3D3D6B); // lighter navy
  static const Color primaryDark    = Color(0xFF0D0D1F); // darker navy
  static const Color primarySurface = Color(0xFFEEEEF8); // very light navy tint
  static const Color primaryFixed   = Color(0xFFE0E0F0); // slightly deeper tint

  // ── Secondary (Warm Amber/Gold — prices, stars, accents) ─────────────────
  static const Color secondary          = Color(0xFF1A1A2E); // navy for price text
  static const Color secondaryLight     = Color(0xFFD4A853); // amber gold
  static const Color secondaryContainer = Color(0xFFFBF3E2); // amber tint bg
  static const Color secondaryFixed     = Color(0xFFF5E6C0);

  // ── Tertiary (Coral/Accent — used sparingly) ──────────────────────────────
  static const Color tertiary          = Color(0xFFE8534A); // coral red
  static const Color tertiaryContainer = Color(0xFFFDEDEC);
  static const Color tertiaryFixed     = Color(0xFFFBD9D7);
  static const Color tertiaryFixedDim  = Color(0xFFF5B4B0);

  // ── Neutrals ──────────────────────────────────────────────────────────────
  static const Color white              = Color(0xFFFFFFFF);
  static const Color background         = Color(0xFFFAFAF8); // warm off-white
  static const Color surface            = Color(0xFFFFFFFF);
  static const Color surfaceVariant     = Color(0xFFF2F0EC); // warm light grey
  static const Color surfaceContainer   = Color(0xFFEDECEA);
  static const Color surfaceContainerLow  = Color(0xFFF5F4F2);
  static const Color surfaceContainerHigh = Color(0xFFE8E6E1);

  // ── Text ──────────────────────────────────────────────────────────────────
  static const Color textPrimary   = Color(0xFF111111);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textHint      = Color(0xFFABABAB);

  // ── Border / Divider ──────────────────────────────────────────────────────
  static const Color border        = Color(0xFFE8E6E1);

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const Color success       = Color(0xFF3DAA6B);
  static const Color error         = Color(0xFFE8534A);
  static const Color warning       = Color(0xFFD4A853);
  static const Color info          = Color(0xFF1A1A2E);

  // ── Misc ──────────────────────────────────────────────────────────────────
  static const Color priceColor    = Color(0xFF1A1A2E); // navy for price
  static const Color discountBadge = Color(0xFFE8534A); // coral red badge
  static const Color starColor     = Color(0xFFD4A853); // amber stars
  static const Color navActive     = Color(0xFF1A1A2E); // navy active nav
  static const Color navInactive   = Color(0xFFABABAB); // grey inactive
  static const Color shimmerBase   = Color(0xFFEFEFED);
  static const Color shadow        = Color(0x0F000000); // very soft shadow
  static const Color cardShadow    = Color(0x0A000000);

  // ── Gradients ─────────────────────────────────────────────────────────────
  // Navy gradient — primary buttons
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF2E2E52)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Amber gradient — AI/AR FAB accent
  static const LinearGradient aiGradient = LinearGradient(
    colors: [Color(0xFF1A1A2E), Color(0xFF3D3D6B)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Auth/Splash background — warm white to light lavender
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFFAFAF8), Color(0xFFEEEEF8), Color(0xFFFAFAF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Banner overlay gradient — darkens bottom of hero images
  static const LinearGradient bannerOverlay = LinearGradient(
    colors: [Colors.transparent, Color(0xCC111111)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  // Glass effect helpers — light & clean
  static Color get glassBackground => const Color(0xFFFFFFFF).withValues(alpha: 0.92);
  static Color get glassBorder     => const Color(0xFF000000).withValues(alpha: 0.07);
  static Color get aiGlow          => const Color(0xFF1A1A2E).withValues(alpha: 0.12);

  // Legacy compat
  static Color? get shimmerHighlight => null;
}
