import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../utils/sharedprefs.dart';
import 'login_viewmodel.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  late final TextEditingController _usernameController;
  late final TextEditingController _userkeyController;

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _userkeyController = TextEditingController();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _userkeyController.dispose();
    super.dispose();
  }

  Future<void> _doSignUp() async {
    final username = _usernameController.text.trim();
    if (username.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a username')));
      return;
    }

    try {
      final uuid = await ref
          .read(loginViewModelProvider.notifier)
          .signUp(username);
      await SharedPrefs.setString('auth_key', uuid);
      if (!mounted) return;
      context.go('/main');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Signup failed: $e')));
    }
  }

  Future<void> _doLogin() async {
    final userkey = _userkeyController.text.trim();
    if (userkey.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please enter a user key')));
      return;
    }

    try {
      await SharedPrefs.setString('auth_key', userkey);
      if (!mounted) return;
      context.go('/main');
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Login failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginViewModelProvider);
    final isLoading = state.isLoading;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _userkeyController,
              decoration: const InputDecoration(
                labelText: 'User Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (!isLoading) ...[
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _doLogin,
                      child: const Text('Login'),
                    ),
                  ),
                ],
              ),
            ],
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(
                labelText: 'Username',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (isLoading) const CircularProgressIndicator(),
            if (!isLoading) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _doSignUp,
                      child: const Text('Sign Up'),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
