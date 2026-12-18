import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/dashboard_models.dart';

/// Reads the desktop-published dashboard snapshot. This repository has no
/// Firestore write methods; the mobile app is read-only by design.
class DashboardRepository {
  DocumentReference<Map<String, dynamic>> get _snapshot => FirebaseFirestore
      .instance
      .collection('dashboardSnapshots')
      .doc('current');

  Stream<DashboardSummary> summary() =>
      _snapshot.snapshots().map(_parseSnapshot);

  Future<DashboardSummary> refresh() async => _parseSnapshot(
    await _snapshot.get(const GetOptions(source: Source.server)),
  );

  DashboardSummary _parseSnapshot(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null) {
      throw StateError('Dashboard data has not been synced from desktop yet.');
    }
    final rawSummary = data['summary'];
    if (rawSummary is! Map) {
      throw StateError('Dashboard summary is missing from Firestore.');
    }
    return DashboardSummary.fromMap(Map<String, dynamic>.from(rawSummary));
  }
}
