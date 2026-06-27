import 'package:flutter/material.dart';
import 'router.dart';
import 'theme.dart';

class FishTermApp extends StatelessWidget {
  const FishTermApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'fishTerm',
      theme: AppTheme.dark,
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
    );
  }
}
