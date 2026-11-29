import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';
import 'app_text_styles.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        splashColor: AppColors.primarySurface.withOpacity(0.2),
        highlightColor: AppColors.primarySurface.withOpacity(0.1),
        splashFactory: InkRipple.splashFactory,

        textTheme: GoogleFonts.manropeTextTheme().copyWith(
          displayLarge:  GoogleFonts.outfit(
              fontSize: 40.sp, fontWeight: FontWeight.w700,
              color: AppColors.primary, letterSpacing: -0.8),
          displayMedium: GoogleFonts.outfit(
              fontSize: 32.sp, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary, letterSpacing: -0.5),
          headlineLarge: GoogleFonts.outfit(
              fontSize: 28.sp, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary, letterSpacing: -0.4),
          headlineMedium: GoogleFonts.outfit(
              fontSize: 22.sp, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary, letterSpacing: -0.3),
          headlineSmall: GoogleFonts.outfit(
              fontSize: 18.sp, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
          titleLarge:   GoogleFonts.outfit(
              fontSize: 16.sp, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary),
          bodyLarge:    GoogleFonts.manrope(
              fontSize: 16.sp, fontWeight: FontWeight.w400,
              color: AppColors.textPrimary, height: 1.6),
          bodyMedium:   GoogleFonts.manrope(
              fontSize: 14.sp, fontWeight: FontWeight.w400,
              color: AppColors.textPrimary),
          labelLarge:   GoogleFonts.manrope(
              fontSize: 14.sp, fontWeight: FontWeight.w600,
              color: AppColors.textPrimary, letterSpacing: 0.1),
          labelMedium:  GoogleFonts.manrope(
              fontSize: 12.sp, fontWeight: FontWeight.w600,
              color: AppColors.textSecondary, letterSpacing: 0.1),
        ),

        scaffoldBackgroundColor: AppColors.background,

        colorScheme: const ColorScheme.light(
          primary:            AppColors.primary,
          primaryContainer:   AppColors.primarySurface,
          secondary:          AppColors.secondary,
          secondaryContainer: AppColors.secondaryContainer,
          tertiary:           AppColors.tertiary,
          surface:            AppColors.surface,
          error:              AppColors.error,
          onPrimary:          AppColors.white,
          onSecondary:        AppColors.white,
          onSurface:          AppColors.textPrimary,
          onSurfaceVariant:   AppColors.textSecondary,
          outline:            AppColors.textHint,
          outlineVariant:     AppColors.border,
        ),

        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.white,
          elevation: 0,
          scrolledUnderElevation: 0,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          centerTitle: false,
          iconTheme: const IconThemeData(color: AppColors.textPrimary),
          titleTextStyle: AppTextStyles.h2,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            elevation: 0,
            shadowColor: Colors.transparent,
            minimumSize: Size(double.infinity, 52.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            textStyle: AppTextStyles.button,
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary, width: 1.5),
            minimumSize: Size(double.infinity, 52.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
            backgroundColor: AppColors.white,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.surfaceVariant,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.error),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: AppColors.error, width: 1.5),
          ),
          hintStyle: AppTextStyles.hint,
          errorStyle: AppTextStyles.caption.copyWith(color: AppColors.error),
        ),

        cardTheme: CardThemeData(
          color: AppColors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14.r),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: EdgeInsets.zero,
        ),

        dividerTheme: const DividerThemeData(
          color: AppColors.border,
          thickness: 1,
          space: 0,
        ),

        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.primary,
          contentTextStyle: AppTextStyles.bodySmall
              .copyWith(color: AppColors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
        ),

        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: AppColors.white,
          indicatorColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          shadowColor: Colors.transparent,
          elevation: 0,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppColors.primary, size: 24);
            }
            return const IconThemeData(
                color: AppColors.navInactive, size: 24);
          }),
        ),

        chipTheme: ChipThemeData(
          backgroundColor: AppColors.surfaceVariant,
          selectedColor: AppColors.primary,
          labelStyle: AppTextStyles.labelMedium,
          side: BorderSide.none,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.r),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 6.h),
        ),

        sliderTheme: const SliderThemeData(
          activeTrackColor: AppColors.primary,
          thumbColor: AppColors.primary,
          inactiveTrackColor: AppColors.border,
          overlayColor: Color(0x1A1A1A2E),
        ),
      );

  static ThemeData get lightTheme => light;
}
