import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'pages/admin_page.dart';
import 'pages/detail_page.dart';
import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/not_found_page.dart';
import 'pages/service_form_page.dart';
import 'providers/auth_provider.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => const NotFoundPage(),
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomePage()),
    GoRoute(
      path: '/servis/:kode',
      builder: (_, state) =>
          DetailPage(kode: state.pathParameters['kode']!),
    ),
    GoRoute(path: '/admin/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/admin', builder: (_, __) => const AdminPage()),
    GoRoute(
      path: '/admin/tambah',
      builder: (_, __) => const ServiceFormPage(),
    ),
    GoRoute(
      path: '/admin/edit/:kode',
      builder: (_, state) =>
          ServiceFormPage(kode: state.pathParameters['kode']),
    ),
  ],
);

class ServisTrackApp extends StatelessWidget {
  const ServisTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: MaterialApp.router(
        title: 'ServisTrack',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xff19c37d),
            brightness: Brightness.dark,
          ),
          scaffoldBackgroundColor: const Color(0xff0b1220),
          cardColor: const Color(0xff151f30),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xff151f30),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        routerConfig: appRouter,
      ),
    );
  }
}
