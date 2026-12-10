import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../models/user.dart';
import '../services/database_helper.dart';
import '../services/session.dart';
import '../widgets/confirm_dialog.dart';

// Tab for players and admins: see and edit your info (Update on User), log out
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Fill the fields with the current values
    _nameController.text = Session.currentUser!.name;
    _phoneController.text = Session.currentUser!.phone;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  // true while the profile is being saved (disables the button)
  bool _isSaving = false;

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final current = Session.currentUser!;

    setState(() => _isSaving = true);
    try {
      if (await DatabaseHelper.instance
          .phoneExists(_phoneController.text, exceptUserId: current.id)) {
        if (!mounted) return;
        showMessage(context, 'This phone number is used by another account',
            isError: true);
        return;
      }

      final updated = User(
        id: current.id,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: current.email,
        password: current.password,
        role: current.role,
      );
      await DatabaseHelper.instance.updateUser(updated);
      Session.currentUser = updated;
      if (!mounted) return;
      showMessage(context, 'Profile updated');
    } catch (error) {
      if (!mounted) return;
      showMessage(context, 'Could not update your profile, please try again',
          isError: true);
    } finally {
      // setState here also refreshes the name shown at the top
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _logout() {
    Session.currentUser = null;
    // Remove every screen and go back to login
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final user = Session.currentUser!;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CircleAvatar(
                radius: 45,
                backgroundColor: AppColors.primary,
                child: Text(
                  user.name[0].toUpperCase(),
                  style: const TextStyle(fontSize: 40, color: Colors.white),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                user.email,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16, color: Colors.grey),
              ),
              Text(
                user.role == 'admin' ? 'Admin' : 'Player',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: AppColors.primary),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Full name',
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your name';
                  }
                  if (value.trim().length < 3) {
                    return 'Name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone',
                  prefixIcon: Icon(Icons.phone),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter your phone number';
                  }
                  if (!RegExp(r'^01[0-9]{9}$').hasMatch(value.trim())) {
                    return 'Phone must be 11 digits and start with 01';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveProfile,
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Changes'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _logout,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.logout),
                label: const Text('Log Out'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
