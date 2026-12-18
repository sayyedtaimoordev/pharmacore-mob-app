import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../../core/formatters.dart';
import '../../../providers.dart';
import '../domain/dashboard_models.dart';

const _ink = Color(0xFF111827);
const _muted = Color(0xFF344256);
const _border = Color(0xFFBCC9D8);
const _canvas = Color(0xFFEAF0F5);
const _teal = Color(0xFF075C59);
const _green = Color(0xFF008768);

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key, required this.shopId});
  final String shopId;

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _refreshing = false;

  Future<void> _refreshFromFirebase() async {
    setState(() => _refreshing = true);
    try {
      await ref.read(dashboardRepositoryProvider).refresh();
      ref.invalidate(dashboardSummaryProvider(widget.shopId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dashboard refreshed from Firebase.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Refresh failed: $error')));
      }
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(dashboardSummaryProvider(widget.shopId));
    final hidden = ref.watch(privacyModeProvider);

    return Scaffold(
      backgroundColor: _canvas,
      body: SafeArea(
        child: summary.when(
          data: (data) => LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 1100;
              final columns = wide
                  ? 4
                  : constraints.maxWidth >= 680
                  ? 3
                  : 2;
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  wide ? 28 : 18,
                  wide ? 22 : 16,
                  wide ? 28 : 18,
                  28,
                ),
                children: [
                  _DashboardHeader(
                    wide: wide,
                    hidden: hidden,
                    refreshing: _refreshing,
                    onRefresh: _refreshFromFirebase,
                    onToggleSales: () =>
                        ref.read(privacyModeProvider.notifier).state = !hidden,
                    onSignOut: () async => FirebaseAuth.instance.signOut(),
                  ),
                  const SizedBox(height: 22),
                  _MetricsGrid(summary: data, columns: columns, hidden: hidden),
                  const SizedBox(height: 24),
                  _NightDutySection(
                    summary: data,
                    columns: constraints.maxWidth < 560 ? 1 : 2,
                    hidden: hidden,
                  ),
                ],
              );
            },
          ),
          loading: () =>
              const Center(child: CircularProgressIndicator(color: _teal)),
          error: (error, stack) =>
              const Center(child: Text('Could not load the dashboard.')),
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({
    required this.wide,
    required this.hidden,
    required this.refreshing,
    required this.onRefresh,
    required this.onToggleSales,
    required this.onSignOut,
  });
  final bool wide;
  final bool hidden;
  final bool refreshing;
  final VoidCallback onRefresh;
  final VoidCallback onToggleSales;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Dashboard',
          style: TextStyle(
            color: _ink,
            fontSize: wide ? 34 : 29,
            height: 1.1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          "Read-only snapshot of today's pharmacy performance.",
          style: TextStyle(color: _muted, fontSize: 15),
        ),
      ],
    );

    final actions = Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: wide ? WrapAlignment.end : WrapAlignment.start,
      children: [
        OutlinedButton.icon(
          onPressed: refreshing ? null : onRefresh,
          icon: refreshing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.refresh),
          label: Text(refreshing ? 'Refreshing…' : 'Refresh'),
        ),
        OutlinedButton.icon(
          onPressed: onToggleSales,
          icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility),
          label: Text(hidden ? 'Show Sales' : 'Hide Sales'),
        ),
        OutlinedButton.icon(
          onPressed: onSignOut,
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );

    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(child: title),
          const SizedBox(width: 20),
          Flexible(child: actions),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [title, const SizedBox(height: 14), actions],
    );
  }
}

class _MetricsGrid extends StatelessWidget {
  const _MetricsGrid({
    required this.summary,
    required this.columns,
    required this.hidden,
  });
  final DashboardSummary summary;
  final int columns;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final entries = <_MetricData>[
      _MetricData(
        "Today's Sales",
        formatRs(summary.todaySales),
        Icons.account_balance_wallet_outlined,
      ),
      _MetricData('This Week', formatRs(summary.weekSales), Icons.trending_up),
      _MetricData(
        'This Month',
        formatRs(summary.monthSales),
        Icons.account_balance_wallet_outlined,
      ),
      _MetricData(
        'Est. Profit Today',
        formatRs(summary.profitToday),
        Icons.trending_up,
        tone: _green,
      ),
      _MetricData(
        'Online Transactions',
        formatRs(summary.onlineTransactions),
        Icons.credit_card_outlined,
        tone: const Color(0xFFE6A400),
        reset: true,
      ),
      _MetricData(
        'Low Stock Items',
        '${summary.lowStockCount}',
        Icons.warning_amber_rounded,
        tone: const Color(0xFFA44710),
        fill: const Color(0xFFFFF1DF),
      ),
      _MetricData(
        'Out of Stock',
        '${summary.outOfStockCount}',
        Icons.inventory_2_outlined,
        tone: const Color(0xFFD20E46),
        fill: const Color(0xFFFFEAF0),
      ),
      _MetricData(
        'Expiring Soon',
        '${summary.expiringCount}',
        Icons.event_busy_outlined,
        tone: const Color(0xFFA44710),
        fill: const Color(0xFFFFF1DF),
      ),
      _MetricData(
        'Expired',
        '${summary.expiredCount}',
        Icons.event_busy_outlined,
        tone: const Color(0xFFD20E46),
        fill: const Color(0xFFFFEAF0),
        subtitle: 'Items past expiry date',
      ),
      _MetricData(
        "Today's Invoices",
        '${summary.todayInvoices}',
        Icons.receipt_long_outlined,
      ),
      _MetricData(
        "Yesterday's Sales",
        formatRs(summary.yesterdaySales),
        Icons.account_balance_wallet_outlined,
      ),
      _MetricData(
        "Yesterday's Profit",
        formatRs(summary.yesterdayProfit),
        Icons.trending_up,
        tone: _green,
      ),
    ];

    final ratio = columns >= 4
        ? 3.12
        : columns == 3
        ? 2.2
        : 1.62;
    return GridView.builder(
      itemCount: entries.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: ratio,
      ),
      itemBuilder: (context, index) => _MetricCard(
        data: entries[index],
        hidden: hidden && entries[index].financial,
      ),
    );
  }
}

class _MetricData {
  const _MetricData(
    this.title,
    this.value,
    this.icon, {
    this.tone = _teal,
    this.fill = const Color(0xFFE8F1F0),
    this.subtitle,
    this.reset = false,
  });
  final String title;
  final String value;
  final IconData icon;
  final Color tone;
  final Color fill;
  final String? subtitle;
  final bool reset;
  bool get financial => value.startsWith('Rs.');
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.data, required this.hidden});
  final _MetricData data;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border, width: 1.15),
        borderRadius: BorderRadius.circular(compact ? 20 : 24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x110B1B2A),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      padding: EdgeInsets.all(compact ? 13 : 20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 6,
                  children: [
                    Text(
                      data.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: data.reset ? data.tone : _muted,
                        fontSize: compact ? 12 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (data.reset) const _DisabledResetBadge(),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  hidden ? '••••••' : data.value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _ink,
                    fontSize: compact ? 22 : 30,
                    height: 1,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (data.subtitle != null) ...[
                  const SizedBox(height: 5),
                  Text(
                    data.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _muted,
                      fontSize: compact ? 10 : 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
          SizedBox(width: compact ? 7 : 14),
          Container(
            width: compact ? 38 : 52,
            height: compact ? 38 : 52,
            decoration: BoxDecoration(
              color: data.fill,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(data.icon, color: data.tone, size: compact ? 21 : 27),
          ),
        ],
      ),
    );
  }
}

class _DisabledResetBadge extends StatelessWidget {
  const _DisabledResetBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: BoxDecoration(
      color: const Color(0xFFE4E8EE),
      borderRadius: BorderRadius.circular(5),
    ),
    child: const Text(
      'Reset',
      style: TextStyle(
        color: _muted,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class _NightDutySection extends StatelessWidget {
  const _NightDutySection({
    required this.summary,
    required this.columns,
    required this.hidden,
  });
  final DashboardSummary summary;
  final int columns;
  final bool hidden;

  String get _shiftWindow {
    final start = DateTime.tryParse(summary.nightShiftStart ?? '');
    final end = DateTime.tryParse(summary.nightShiftEnd ?? '');
    if (start == null || end == null) return 'Current shift';
    final time = DateFormat.jm();
    return '${time.format(start.toLocal())} – ${time.format(end.toLocal())}';
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      padding: EdgeInsets.all(compact ? 13 : 18),
      decoration: BoxDecoration(
        color: const Color(0xFFE0E9EC),
        border: Border.all(color: const Color(0xFFB8D3D4), width: 1.2),
        borderRadius: BorderRadius.circular(compact ? 20 : 26),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: compact ? 42 : 54,
                height: compact ? 42 : 54,
                decoration: BoxDecoration(
                  color: const Color(0xFFD0E0E2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  Icons.nightlight_round,
                  color: _teal,
                  size: compact ? 23 : 28,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Night Duty',
                      style: TextStyle(
                        color: _ink,
                        fontSize: compact ? 18 : 22,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      compact
                          ? 'Live Shift\n($_shiftWindow)'
                          : 'Live Shift ($_shiftWindow)',
                      style: TextStyle(
                        color: _muted,
                        fontSize: compact ? 10 : 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (!compact) const _AdminViewBadge(),
            ],
          ),
          if (compact) ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerRight,
              child: _AdminViewBadge(),
            ),
          ],
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: columns == 1 ? 2.1 : 3.12,
            children: [
              _MetricCard(
                data: _MetricData(
                  'Night Sell',
                  formatRs(summary.nightSell),
                  Icons.nightlight_round,
                ),
                hidden: hidden,
              ),
              _MetricCard(
                data: _MetricData(
                  'Night Profit',
                  formatRs(summary.nightProfit),
                  Icons.trending_up,
                  tone: _green,
                  fill: const Color(0xFFECF7F3),
                ),
                hidden: hidden,
              ),
              _MetricCard(
                data: _MetricData(
                  'Night Invoices',
                  '${summary.nightInvoices}',
                  Icons.receipt_long_outlined,
                ),
                hidden: false,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdminViewBadge extends StatelessWidget {
  const _AdminViewBadge();
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
    decoration: BoxDecoration(
      border: Border.all(color: _border),
      borderRadius: BorderRadius.circular(18),
    ),
    child: const Text(
      'Admin View',
      style: TextStyle(color: _ink, fontSize: 12),
    ),
  );
}
