import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension StringExt on String {
  bool get isValidEmail =>
      RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);

  bool get isValidPhone => RegExp(r'^03\d{9}$').hasMatch(this);

  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';

  String get titleCase => split(' ').map((w) => w.capitalize).join(' ');

  String truncate(int max) =>
      length <= max ? this : '${substring(0, max)}...';
}

extension NumExt on num {
  String get pkr {
    final abs = toInt().abs();
    final formatted = abs.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return 'Rs. $formatted';
  }

  SizedBox get hGap => SizedBox(width: toDouble().w);
  SizedBox get vGap => SizedBox(height: toDouble().h);
}

extension ContextExt on BuildContext {
  double get width  => MediaQuery.of(this).size.width;
  double get height => MediaQuery.of(this).size.height;
  bool get isSmall  => width < 380;
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;

  void showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.all(16.w),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
      ),
    );
  }

  void pop([dynamic result]) => Navigator.of(this).pop(result);
}

extension ListExt<T> on List<T> {
  List<T> get unique => toSet().toList();
}

extension DateTimeExt on DateTime {
  String get formatted {
    final months = [
      '', 'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '$day ${months[month]} $year';
  }
}