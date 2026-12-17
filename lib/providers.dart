import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'features/dashboard/data/dashboard_repository.dart';
import 'features/dashboard/domain/dashboard_models.dart';

final dashboardRepositoryProvider = Provider((ref) => DashboardRepository());
final dashboardSummaryProvider =
    StreamProvider.family<DashboardSummary, String>(
      (ref, shop) => ref.watch(dashboardRepositoryProvider).summary(),
    );
final darkModeProvider = StateProvider((ref) => false);
final privacyModeProvider = StateProvider((ref) => false);
