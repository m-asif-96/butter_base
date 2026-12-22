import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_pages.dart';
import '../../../core/services/firebase/admin_auth_service.dart';
import 'admin_view.dart';

/// `/admin` entry: shows the login form until the user is a verified admin.
/// AdminController (and its data loading) is only created once AdminView builds.
class AdminGateView extends StatelessWidget {
  const AdminGateView({super.key});

  @override
  Widget build(BuildContext context) {
    // Mock/test mode (no Firebase): data is local, no auth to check.
    if (Firebase.apps.isEmpty) return const AdminView();
    final auth = Get.find<AdminAuthService>();
    return Obx(() {
      if (auth.isChecking.value) {
        return const Scaffold(
          backgroundColor: AppColors.background,
          body: Center(
            child: CircularProgressIndicator(color: AppColors.butterGold),
          ),
        );
      }
      if (auth.isAdmin.value) return const AdminView();
      return _AdminLoginForm(auth: auth);
    });
  }
}

class _AdminLoginForm extends StatefulWidget {
  const _AdminLoginForm({required this.auth});
  final AdminAuthService auth;

  @override
  State<_AdminLoginForm> createState() => _AdminLoginFormState();
}

class _AdminLoginFormState extends State<_AdminLoginForm> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) return;
    setState(() => _busy = true);
    await widget.auth.signIn(_email.text, _password.text);
    if (mounted) setState(() => _busy = false);
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = widget.auth;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Card(
            color: AppColors.surface,
            margin: const EdgeInsets.all(20),
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: AutofillGroup(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Butter Base Admin',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.espresso,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (auth.user.value != null) ...[
                      Text(
                        'Signed in as ${auth.user.value!.email}, but this account has no admin access.',
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton(
                        onPressed: auth.signOut,
                        child: const Text('Sign out'),
                      ),
                    ] else ...[
                      TextField(
                        controller: _email,
                        keyboardType: TextInputType.emailAddress,
                        autofillHints: const [AutofillHints.email],
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _password,
                        obscureText: true,
                        autofillHints: const [AutofillHints.password],
                        decoration: const InputDecoration(
                          labelText: 'Password',
                        ),
                        onSubmitted: (_) => _submit(),
                      ),
                      const SizedBox(height: 12),
                      Obx(
                        () => auth.error.value.isEmpty
                            ? const SizedBox.shrink()
                            : Text(
                                auth.error.value,
                                style: const TextStyle(color: Colors.red),
                              ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _busy ? null : _submit,
                        child: Text(_busy ? 'Signing in…' : 'Sign in'),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => Get.offAllNamed(AppRoutes.home),
                      child: const Text('Back to store'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
