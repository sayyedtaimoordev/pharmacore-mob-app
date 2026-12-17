import '../domain/dashboard_models.dart';

/// Local read-only snapshot. Replace this source to display live pharmacy data.
class DashboardRepository {
  Stream<DashboardSummary> summary() => Stream.value(const DashboardSummary());
}
