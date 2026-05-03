import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('Login'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => context.go('/teacher'),
              child: const Text('Teacher'),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => context.go('/student'),
              child: const Text('Student'),
            ),
          ],
        ),
      ),
    );
  }
}
