import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:likecook_app/routes/app_routes.dart';
import 'package:likecook_app/theme/app_theme.dart';

void main() {
  runApp(const ProviderScope(child: LikeCookApp()));
}

class LikeCookApp extends StatelessWidget {
  const LikeCookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LikeCook',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.home,
      routes: AppRoutes.routes,
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );
  }
}
// test