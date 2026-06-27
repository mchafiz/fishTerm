import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ponytail: stub — full routes wired in Task 8
final appRouter = GoRouter(
  initialLocation: '/auth',
  routes: [
    GoRoute(
      path: '/auth',
      builder: (context, state) => const Scaffold(
        body: Center(child: Text('fishTerm — scaffold')),
      ),
    ),
  ],
);
