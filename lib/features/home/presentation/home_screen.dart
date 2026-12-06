import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:new_words/providers/auth_provider.dart'; // Updated import
import 'package:new_words/theme/new_words_theme.dart';

class HomeScreen extends StatelessWidget {
  static const routeName = '/home'; // Added routeName

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final colors = context.newWordsPalette;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => auth.logout(),
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle, size: 80, color: colors.accent),
            SizedBox(height: 16),
            Text('Login Successful', style: theme.textTheme.titleLarge),
          ],
        ),
      ),
    );
  }
}
