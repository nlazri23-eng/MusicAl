import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/dev_users.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();
    await auth.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (auth.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(auth.error!), backgroundColor: Colors.red),
      );
      return;
    }

    _navigateByRole(auth);
  }

  void _navigateByRole(AuthProvider auth) {
    final role = auth.currentUser?.role;
    switch (role) {
      case UserRole.platformAdmin:
        Navigator.pushReplacementNamed(context, AppRoutes.adminPanel);
      case UserRole.businessOwner:
        Navigator.pushReplacementNamed(context, AppRoutes.businessDashboard);
      case UserRole.eventOrganizer:
        Navigator.pushReplacementNamed(context, AppRoutes.eventCreate);
      default:
        Navigator.pushReplacementNamed(context, AppRoutes.joinRoom);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = context.watch<AuthProvider>().loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Sign In')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) =>
                    v == null || !v.contains('@') ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                decoration: const InputDecoration(labelText: 'Password'),
                obscureText: true,
                validator: (v) =>
                    v == null || v.length < 6 ? 'Min 6 characters' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign In'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () =>
                    Navigator.pushNamed(context, AppRoutes.signup),
                child: const Text("Don't have an account? Sign up"),
              ),
              if (kDebugMode) ...[
                const Divider(height: 32),
                const Text(
                  'Dev Quick Login',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const SizedBox(height: 8),
                _DevLoginButton(
                  label: 'User — Alex Johnson',
                  color: Colors.blue,
                  onTap: () {
                    context.read<AuthProvider>().setDevUser(DevUsers.regularUser);
                    _navigateByRole(context.read<AuthProvider>());
                  },
                ),
                _DevLoginButton(
                  label: 'Business Owner — Sarah Mitchell',
                  color: Colors.orange,
                  onTap: () {
                    context.read<AuthProvider>().setDevUser(DevUsers.businessOwner);
                    _navigateByRole(context.read<AuthProvider>());
                  },
                ),
                _DevLoginButton(
                  label: 'Admin — CrowDJ Admin',
                  color: Colors.red,
                  onTap: () {
                    context.read<AuthProvider>().setDevUser(DevUsers.admin);
                    _navigateByRole(context.read<AuthProvider>());
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _DevLoginButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DevLoginButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(foregroundColor: color, side: BorderSide(color: color)),
          child: Text(label),
        ),
      ),
    );
  }
}
