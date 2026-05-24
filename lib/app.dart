import 'package:flutter/material.dart';

import 'router/app_router.dart';

class VirtualDisplayApp extends StatelessWidget {
  const VirtualDisplayApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Virtual Display Manager',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
        fontFamily: 'Segoe UI',
      ),
      routerConfig: appRouter,
    );
  }
}
