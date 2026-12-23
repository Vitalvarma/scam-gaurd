import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'features/dashboard/dashboard_screen.dart';

class ScamGuardApp extends StatelessWidget {
  const ScamGuardApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'ScamGuard', debugShowCheckedModeBanner: false,
    theme: AppTheme.dark, home: const DashboardScreen(),
  );
}
