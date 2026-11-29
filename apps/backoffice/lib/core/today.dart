import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Qué día es hoy para quien usa el panel. Los tests ponen el suyo.
final todayProvider = Provider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});
