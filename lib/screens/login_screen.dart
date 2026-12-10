import 'package:flutter/material.dart';

import '../services/database_helper.dart';
import '../services/session.dart';
import '../theme/app_colors.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/padel_logo.dart';
import '../widgets/role_toggle.dart';

// Screen 1: player login (Figma "01 · Player Login")
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  Map<String, num> _stats = {'courts': 0, 'cities': 0, 'bookings': 0};

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Real numbers from the database for the brand panel
  Future<void> _loadStats() async {
    final stats = await DatabaseHelper.instance.getLoginStats();
    if (!mounted) return;
    setState(() {
      _stats = stats;
    });
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    final user = await DatabaseHelper.instance.login(
      _emailController.text,
      _passwordController.text,
      'player',
    );
    if (!mounted) return;

    if (user == null) {
      showMessage(context, 'Wrong email or password', isError: true);
      return;
    }

    // Remember who logged in, then open the player home
    Session.currentUser = user;
    showMessage(context, 'Welcome, ${user.name}');
    Navigator.pushReplacementNamed(context, '/player-home');
  }

  Widget _stat(String value, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(label, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ---------- Brand panel (dark green) ----------
            Container(
              padding: EdgeInsets.fromLTRB(
                  24, MediaQuery.of(context).padding.top + 24, 24, 28),
              decoration: const BoxDecoration(
                color: AppColors.dark,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const PadelLogo(onDark: true),
                  const SizedBox(height: 28),
                  const Text(
                    'Book your next padel match in minutes',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Find courts near you, pick a time slot and pay online.',
                    style: TextStyle(fontSize: 15, color: Colors.white70),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _stat('${_stats['courts']}', 'Courts'),
                      _stat('${_stats['cities']}', 'Cities'),
                      _stat('${_stats['bookings']}', 'Bookings'),
                    ],
                  ),
                ],
              ),
            ),

            // ---------- Form panel ----------
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    RoleToggle(
                      selectedRole: 'player',
                      onChanged: (role) {
                        if (role == 'admin') {
                          Navigator.pushNamed(context, '/admin-login');
                        }
                      },
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Welcome back',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Log in to search courts, book time slots and manage your reservations.',
                      style: TextStyle(color: AppColors.grey),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your email';
                        }
                        if (!value.contains('@')) {
                          return 'Invalid email address';
                        }
                        return null; // null means valid
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 6) {
                          return 'Password must be at least 6 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _login,
                      child: const Text('Log in'),
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      children: [
                        Expanded(child: Divider()),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('or',
                              style: TextStyle(color: AppColors.grey)),
                        ),
                        Expanded(child: Divider()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/register'),
                      child: const Text('Create an account'),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'By continuing you agree to the Terms of Service and Privacy Policy.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.grey),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
