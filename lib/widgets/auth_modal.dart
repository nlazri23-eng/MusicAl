import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'dev_quick_login.dart';
import 'gradient_button.dart';

Future<void> showAuthModal(BuildContext context, {VoidCallback? onSuccess}) {
  final auth = context.read<AuthProvider>();
  return Navigator.push(
    context,
    MaterialPageRoute(
      builder: (ctx) => ChangeNotifierProvider.value(
        value: auth,
        child: _AuthModal(onSuccess: onSuccess),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------
// Container — holds the toggle state between login and sign-up
// ---------------------------------------------------------------------------

class _AuthModal extends StatefulWidget {
  const _AuthModal({this.onSuccess});
  final VoidCallback? onSuccess;

  @override
  State<_AuthModal> createState() => _AuthModalState();
}

class _AuthModalState extends State<_AuthModal> {
  bool _showLogin = true;

  void _handleSuccess() {
    Navigator.pop(context);
    widget.onSuccess?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: _showLogin
            ? _LoginForm(
                onSuccess: _handleSuccess,
                onSwitchToSignUp: () => setState(() => _showLogin = false),
              )
            : _SignUpForm(
                onSuccess: _handleSuccess,
                onSwitchToLogin: () => setState(() => _showLogin = true),
              ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Login form
// ---------------------------------------------------------------------------

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.onSuccess, required this.onSwitchToSignUp});
  final VoidCallback onSuccess;
  final VoidCallback onSwitchToSignUp;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().mockSignIn(_emailCtrl.text.trim());
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            _BackButton(onTap: () => Navigator.pop(context)),
            const SizedBox(height: 32),
            const Center(child: _Logo()),
            const SizedBox(height: 24),
            const Text(
              'Welcome back',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Log in to your MusicAL account',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 32),
            const _FieldLabel('Email or Username'),
            const SizedBox(height: 8),
            _InputField(
              controller: _emailCtrl,
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 20),
            const _FieldLabel('Password'),
            const SizedBox(height: 8),
            _InputField(
              controller: _passwordCtrl,
              hint: '••••••••',
              obscureText: _obscure,
              validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscure = !_obscure),
                child: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () => Navigator.pushNamed(context, '/forgot-password'),
                child: const Text(
                  'Forgot password?',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE26E80),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(label: 'Log In', onPressed: _submit),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: widget.onSwitchToSignUp,
              child: RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  text: "Don't have an account? ",
                  style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                  children: [
                    TextSpan(
                      text: 'Sign Up',
                      style: TextStyle(
                        color: Color(0xFFE26E80),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            DevQuickLogin(onLogin: (_) => widget.onSuccess()),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Sign-up form
// ---------------------------------------------------------------------------

class _SignUpForm extends StatefulWidget {
  const _SignUpForm({required this.onSuccess, required this.onSwitchToLogin});
  final VoidCallback onSuccess;
  final VoidCallback onSwitchToLogin;

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().mockSignUp(
          fullName: _nameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phone: _phoneCtrl.text.trim(),
          username: _usernameCtrl.text.trim(),
        );
    widget.onSuccess();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 8),
            _BackButton(onTap: () => Navigator.pop(context)),
            const SizedBox(height: 24),
            const Center(child: _Logo()),
            const SizedBox(height: 20),
            const Text(
              'Create Account',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Join MusicAL and start earning rewards',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 28),
            const _FieldLabel('Full Name'),
            const SizedBox(height: 8),
            _InputField(
              controller: _nameCtrl,
              hint: 'Alex Johnson',
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Email'),
            const SizedBox(height: 8),
            _InputField(
              controller: _emailCtrl,
              hint: 'you@example.com',
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Phone Number'),
            const SizedBox(height: 8),
            _InputField(
              controller: _phoneCtrl,
              hint: '+1 555-0123',
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Username'),
            const SizedBox(height: 8),
            _InputField(
              controller: _usernameCtrl,
              hint: 'alexj',
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Password'),
            const SizedBox(height: 8),
            _InputField(
              controller: _passwordCtrl,
              hint: '••••••••',
              obscureText: _obscure,
              validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscure = !_obscure),
                child: Icon(
                  _obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(label: 'Sign Up', onPressed: _submit),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: widget.onSwitchToLogin,
              child: RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  text: 'Already have an account? ',
                  style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                  children: [
                    TextSpan(
                      text: 'Log In',
                      style: TextStyle(
                        color: Color(0xFFE26E80),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared local widgets
// ---------------------------------------------------------------------------

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE0E0E0)),
          ),
          child: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF1A1A1A)),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Color(0xFF5E5E5E),
      ),
    );
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller,
    required this.hint,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String hint;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, color: Color(0xFFBBBBBB)),
        filled: true,
        fillColor: const Color(0xFFEEEEEE),
        suffixIcon: suffixIcon != null
            ? Padding(padding: const EdgeInsets.only(right: 12), child: suffixIcon)
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
