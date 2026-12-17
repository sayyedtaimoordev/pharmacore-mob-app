import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme.dart';
import 'features/dashboard/presentation/dashboard_screen.dart';
import 'providers.dart';

void main() {
  runApp(const ProviderScope(child: PharmaCoreApp()));
}

class PharmaCoreApp extends ConsumerWidget {
  const PharmaCoreApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkModeProvider);
    return MaterialApp(
      title: 'PharmaCore Live',
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const DashboardScreen(shopId: 'local'),
    );
  }
}
