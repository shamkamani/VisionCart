/// lib/features/admin/dashboard/providers/admin_dashboard_provider.dart  ← NEW

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../data/models/admin_stats_model.dart';
import '../../../../providers/repositories/admin_repository_provider.dart';

/// AsyncNotifier that fetches dashboard KPIs once and exposes a refresh.
class AdminDashboardNotifier extends AsyncNotifier<AdminStatsModel> {
  @override
  Future<AdminStatsModel> build() => _fetch();

  Future<AdminStatsModel> _fetch() =>
      ref.read(adminRepositoryProvider).getStats();

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_fetch);
  }
}

final adminDashboardProvider =
    AsyncNotifierProvider<AdminDashboardNotifier, AdminStatsModel>(
        AdminDashboardNotifier.new);