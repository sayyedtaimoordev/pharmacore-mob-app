num _number(Object? value) =>
    value is num ? value : num.tryParse('$value') ?? 0;

class DashboardSummary {
  const DashboardSummary({
    this.todaySales = 0,
    this.yesterdaySales = 0,
    this.profitToday = 0,
    this.yesterdayProfit = 0,
    this.todayInvoices = 0,
    this.weekSales = 0,
    this.monthSales = 0,
    this.onlineTransactions = 0,
    this.lowStockCount = 0,
    this.outOfStockCount = 0,
    this.expiringCount = 0,
    this.expiredCount = 0,
  });
  final num todaySales,
      yesterdaySales,
      profitToday,
      yesterdayProfit,
      weekSales,
      monthSales,
      onlineTransactions;
  final int todayInvoices,
      lowStockCount,
      outOfStockCount,
      expiringCount,
      expiredCount;
  factory DashboardSummary.fromMap(Map<String, dynamic> m) => DashboardSummary(
    todaySales: _number(m['todaySales']),
    yesterdaySales: _number(m['yesterdaySales']),
    profitToday: _number(m['profitToday']),
    yesterdayProfit: _number(m['yesterdayProfit']),
    todayInvoices: _number(m['todayInvoices']).toInt(),
    weekSales: _number(m['weekSales']),
    monthSales: _number(m['monthSales']),
    onlineTransactions: _number(m['onlineTransactions']),
    lowStockCount: _number(m['lowStockCount']).toInt(),
    outOfStockCount: _number(m['outOfStockCount']).toInt(),
    expiringCount: _number(m['expiringCount']).toInt(),
    expiredCount: _number(m['expiredCount']).toInt(),
  );
}
