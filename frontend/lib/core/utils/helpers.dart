import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Helpers {
  Helpers._();

  static String formatPrice(num price) {
    final f = NumberFormat('#,##0', 'en_US');
    return 'Rs. ${f.format(price)}';
  }

  static int discountPercent(num original, num discounted) {
    if (original <= 0) return 0;
    return (((original - discounted) / original) * 100).round();
  }

  static String formatDate(DateTime d) => DateFormat('dd MMM yyyy').format(d);

  static String timeAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inDays > 30) return formatDate(d);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  /// Backend sends image as:
  /// 1. Data URL:  data:image/jpeg;base64,/9j/...
  /// 2. Buffer:    {type:'Buffer', data:[...]}
  /// 3. Raw list:  [255, 216, ...]
  /// 4. Plain base64 string
  static Uint8List? parseImageBuffer(dynamic raw) {
    if (raw == null) return null;

    if (raw is Map && raw['type'] == 'Buffer') {
      final list = raw['data'];
      if (list is List) return Uint8List.fromList(list.cast<int>());
    }

    if (raw is List) return Uint8List.fromList(raw.cast<int>());

    if (raw is String) {
      // Data URL format: data:image/jpeg;base64,/9j/...
      if (raw.contains(';base64,')) {
        try {
          final base64Str = raw.split(';base64,').last;
          return base64Decode(base64Str);
        } catch (_) {}
      }
      // Plain base64
      try { return base64Decode(raw); } catch (_) {}
    }

    return null;
  }

  static void showSnack(BuildContext context, String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: error ? Colors.red.shade700 : Colors.green.shade700,
      behavior: SnackBarBehavior.floating,
    ));
  }
}