import 'package:intl/intl.dart';

final _currency = NumberFormat('#,##0.##', 'en_PK');
String formatRs(num value) => 'Rs. ${_currency.format(value)}';
