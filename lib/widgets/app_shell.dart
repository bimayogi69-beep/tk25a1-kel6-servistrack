import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final Widget child;

  const AppShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: InkWell(
            onTap: () => context.go('/'),
            child: const Text(
              '🖥 ServisTrack',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => context.go('/admin/login'),
              child: const Text('Admin'),
            ),
            const SizedBox(width: 12),
          ],
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: child,
            ),
          ),
        ),
      );
}
