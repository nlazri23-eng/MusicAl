import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  int _step = 1;
  UserRole _role = UserRole.registeredUser;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args =
        ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && args['role'] is UserRole) {
      _role = args['role'] as UserRole;
    }
  }

  // ── Step 1 ──────────────────────────────────────────────────────────────────
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;

  // ── Step 2 (mocked) ─────────────────────────────────────────────────────────
  final _venueNameCtrl = TextEditingController();
  final _venueEmailCtrl = TextEditingController();
  final _venueAddressCtrl = TextEditingController();
  final _venuePhoneCtrl = TextEditingController();
  final _venueWebsiteCtrl = TextEditingController();
  final _venueInstagramCtrl = TextEditingController();
  final _venueFacebookCtrl = TextEditingController();
  final _venueTiktokCtrl = TextEditingController();
  final _venueYoutubeCtrl = TextEditingController();
  String _businessType = 'Cafe / Restaurant';
  bool _logoUploaded = false;
  bool _photosUploaded = false;
  // ── Step 3 (mocked) ─────────────────────────────────────────────────────────
  String _selectedPlan = 'Starter';

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _venueNameCtrl.dispose();
    _venueEmailCtrl.dispose();
    _venueAddressCtrl.dispose();
    _venuePhoneCtrl.dispose();
    _venueWebsiteCtrl.dispose();
    _venueInstagramCtrl.dispose();
    _venueFacebookCtrl.dispose();
    _venueTiktokCtrl.dispose();
    _venueYoutubeCtrl.dispose();
    super.dispose();
  }

  // ── Step 1 submit ────────────────────────────────────────────────────────────
  Future<void> _submitStep1() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final email = _emailCtrl.text.trim();
    final username = email.split('@').first;
    await auth.signUp(
      email: email,
      password: _passwordCtrl.text,
      fullName: _fullNameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      username: username,
      role: _role,
    );
    if (!mounted) return;
    if (auth.error != null) return;
    // Business owners continue to venue setup steps; everyone else goes home.
    if (_role == UserRole.businessOwner) {
      setState(() => _step = 2);
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context, AppRoutes.authGate, (_) => false);
    }
  }

  void _back() {
    if (_step > 1) {
      setState(() => _step--);
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: _step == 1
            ? _buildStep1(auth)
            : _step == 2
                ? _buildStep2()
                : _buildStep3(),
      ),
    );
  }

  Widget _backButton() => Align(
        alignment: Alignment.centerLeft,
        child: GestureDetector(
          onTap: _back,
          child: Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF1A1A1A)),
          ),
        ),
      );

  // ── Step 1 – Personal Details ─────────────────────────────────────────────
  Widget _buildStep1(AuthProvider auth) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _backButton(),
            const SizedBox(height: 28),
            const Center(child: _StepChip(step: 1, total: 3)),
            const SizedBox(height: 20),
            const Center(
              child: Text('Sign up to host',
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text('Create your host account to set up a venue room',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E))),
            ),
            const SizedBox(height: 28),
            const _FieldLabel('Your full name'),
            const SizedBox(height: 8),
            _InputField(controller: _fullNameCtrl, hint: 'Alex Johnson',
                prefixIcon: Icons.person_outline,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 18),
            const _FieldLabel('Email address'),
            const SizedBox(height: 8),
            _InputField(controller: _emailCtrl, hint: 'you@example.com',
                prefixIcon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null),
            const SizedBox(height: 18),
            const _FieldLabel('Your phone number'),
            const SizedBox(height: 8),
            _InputField(controller: _phoneCtrl, hint: '+1 555-0123',
                prefixIcon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) => v == null || v.isEmpty ? 'Required' : null),
            const SizedBox(height: 18),
            const _FieldLabel('Password'),
            const SizedBox(height: 8),
            _InputField(
              controller: _passwordCtrl,
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePassword,
              validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscurePassword = !_obscurePassword),
                child: Icon(
                  _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20, color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Confirm password'),
            const SizedBox(height: 8),
            _InputField(
              controller: _confirmCtrl,
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscureConfirm,
              validator: (v) => v != _passwordCtrl.text ? 'Passwords do not match' : null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
                child: Icon(
                  _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20, color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 28),
            auth.loading
                ? const Center(child: SizedBox(width: 28, height: 28,
                    child: CircularProgressIndicator(strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation(Color(0xFFE26E80)))))
                : GradientButton(label: 'Continue', onPressed: _submitStep1),
            if (auth.error != null) ...[
              const SizedBox(height: 14),
              _ErrorBanner(auth.error!),
            ],
            const SizedBox(height: 20),
            Center(
              child: GestureDetector(
                onTap: () => Navigator.pushReplacementNamed(context, AppRoutes.login),
                child: RichText(
                  text: const TextSpan(
                    text: 'Already have an account? ',
                    style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                    children: [
                      TextSpan(text: 'Log In',
                          style: TextStyle(color: Color(0xFFE26E80), fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  // ── Step 2 – Venue Details ────────────────────────────────────────────────
  Widget _buildStep2() {
    const types = [
      ('Cafe / Restaurant', Icons.local_cafe_rounded),
      ('Gym', Icons.fitness_center_rounded),
      ('Travel Agency', Icons.flight_rounded),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          _backButton(),
          const SizedBox(height: 28),
          const Center(child: _StepChip(step: 2, total: 3)),
          const SizedBox(height: 20),
          const Text('Venue Details',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 4),
          const Text('Tell us about your venue',
              style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E))),
          const SizedBox(height: 20),

          // Venue Info
          _SectionCard(
            icon: Icons.grid_view_rounded,
            title: 'Venue Info',
            child: Column(children: [
              _IconField(ctrl: _venueNameCtrl, hint: 'The Cozy Bean', icon: Icons.storefront_rounded),
              const SizedBox(height: 12),
              _IconField(ctrl: _venueEmailCtrl, hint: 'hello@thecozybean.com', icon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _IconField(ctrl: _venuePhoneCtrl, hint: '+1 (555) 000-0000', icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 12),
              _IconField(ctrl: _venueAddressCtrl, hint: '123 Main St, City', icon: Icons.location_on_outlined),
              const SizedBox(height: 12),
            ]),
          ),
          const SizedBox(height: 14),

          // Business Type
          _SectionCard(
            icon: Icons.people_alt_rounded,
            title: 'Business Type',
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: types.map((t) {
                final selected = _businessType == t.$1;
                return GestureDetector(
                  onTap: () => setState(() => _businessType = t.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFE26E80) : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: selected ? const Color(0xFFE26E80) : const Color(0xFFE0E0E0)),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(t.$2, size: 14,
                          color: selected ? Colors.white : const Color(0xFF9E9E9E)),
                      const SizedBox(width: 6),
                      Text(t.$1,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: selected ? Colors.white : const Color(0xFF5E5E5E))),
                    ]),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 14),

          // Media
          _SectionCard(
            icon: Icons.photo_library_rounded,
            title: 'Media',
            child: Column(children: [
              _UploadRow(
                icon: Icons.image_outlined,
                label: _logoUploaded ? 'Logo uploaded ✓' : 'Upload logo',
                uploaded: _logoUploaded,
                onTap: () => setState(() => _logoUploaded = true),
              ),
              const SizedBox(height: 10),
              _UploadRow(
                icon: Icons.collections_outlined,
                label: _photosUploaded ? 'Photos uploaded ✓' : 'Upload venue photos',
                uploaded: _photosUploaded,
                onTap: () => setState(() => _photosUploaded = true),
              ),
            ]),
          ),
          const SizedBox(height: 14),

          // Online Presence
          _SectionCard(
            icon: Icons.language_rounded,
            title: 'Online Presence',
            child: Column(children: [
              _IconField(ctrl: _venueWebsiteCtrl, hint: 'www.yourvenuesite.com', icon: Icons.public_rounded,
                  keyboardType: TextInputType.url),
              const SizedBox(height: 12),
              _IconField(ctrl: _venueInstagramCtrl, hint: 'Instagram (@handle)', icon: Icons.camera_alt_outlined),
              const SizedBox(height: 12),
              _IconField(ctrl: _venueFacebookCtrl, hint: 'Facebook (page name or URL)', icon: Icons.facebook_rounded),
              const SizedBox(height: 12),
              _IconField(ctrl: _venueTiktokCtrl, hint: 'TikTok (@handle)', icon: Icons.music_note_rounded),
              const SizedBox(height: 12),
              _IconField(ctrl: _venueYoutubeCtrl, hint: 'YouTube (channel name or URL)', icon: Icons.play_circle_outline_rounded),
            ]),
          ),
          const SizedBox(height: 24),

          GradientButton(
            label: 'Continue to Subscription',
            onPressed: () => setState(() => _step = 3),
            icon: const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 18),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  // ── Step 3 – Subscription ─────────────────────────────────────────────────
  Widget _buildStep3() {
    const plans = [
      _PlanData(
        name: 'Free',
        price: '\$0',
        period: 'forever',
        features: ['1 active room', 'Basic analytics', 'Up to 50 guests'],
        recommended: false,
      ),
      _PlanData(
        name: 'Starter',
        price: '\$29',
        period: 'per month',
        features: ['3 active rooms', 'Full analytics', 'Up to 200 guests', 'Loyalty program'],
        recommended: false,
      ),
      _PlanData(
        name: 'Pro',
        price: '\$79',
        period: 'per month',
        features: ['Unlimited rooms', 'Advanced analytics', 'Unlimited guests',
            'Loyalty + Promotions', 'Priority support'],
        recommended: true,
      ),
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 16),
          _backButton(),
          const SizedBox(height: 28),
          const Center(child: _StepChip(step: 3, total: 3)),
          const SizedBox(height: 20),
          const Text('Choose a Plan',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 4),
          const Text('You can upgrade or cancel anytime',
              style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E))),
          const SizedBox(height: 20),
          ...plans.map((p) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: _PlanCard(
              plan: p,
              selected: _selectedPlan == p.name,
              onTap: () => setState(() => _selectedPlan = p.name),
            ),
          )),
          const SizedBox(height: 8),
          GradientButton(
            label: 'Start Free Trial',
            onPressed: () => Navigator.pushReplacementNamed(
              context,
              AppRoutes.guestRoom,
              arguments: {
                'roomCode': 'VEN001',
                'venueName': 'Your Venue',
                'mode': 'cafe',
                'isOwner': true,
              },
            ),
          ),
          const SizedBox(height: 12),
          const Center(
            child: Text('No credit card required for free plan',
                style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step chip
// ─────────────────────────────────────────────────────────────────────────────

class _StepChip extends StatelessWidget {
  const _StepChip({required this.step, required this.total});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFDE8EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'STEP $step OF $total',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFFE26E80),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 2 helpers
// ─────────────────────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.icon, required this.title, required this.child});
  final IconData icon;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Container(
              width: 28, height: 28,
              decoration: BoxDecoration(color: const Color(0xFFFDE8EC), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, size: 15, color: const Color(0xFFE26E80)),
            ),
            const SizedBox(width: 10),
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
          ]),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _IconField extends StatelessWidget {
  const _IconField({required this.ctrl, required this.hint, required this.icon, this.keyboardType});
  final TextEditingController ctrl;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF9E9E9E)),
        filled: true,
        fillColor: const Color(0xFFF5F5F5),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      ),
    );
  }
}

class _UploadRow extends StatelessWidget {
  const _UploadRow({required this.icon, required this.label, required this.uploaded, required this.onTap});
  final IconData icon;
  final String label;
  final bool uploaded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(children: [
          Icon(icon, size: 18, color: const Color(0xFF9E9E9E)),
          const SizedBox(width: 10),
          Expanded(child: Text(label,
              style: TextStyle(fontSize: 14,
                  color: uploaded ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E)))),
          Icon(uploaded ? Icons.check_circle_rounded : Icons.add_rounded,
              size: 18, color: uploaded ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E)),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Step 3 helpers
// ─────────────────────────────────────────────────────────────────────────────

class _PlanData {
  const _PlanData({
    required this.name, required this.price, required this.period,
    required this.features, required this.recommended,
  });
  final String name;
  final String price;
  final String period;
  final List<String> features;
  final bool recommended;
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.plan, required this.selected, required this.onTap});
  final _PlanData plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFFDE8EC) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: selected ? const Color(0xFFE26E80) : const Color(0xFFE8E8E8),
              width: selected ? 1.5 : 1),
          boxShadow: selected ? [] : [
            BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text(plan.name,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold,
                    color: selected ? const Color(0xFFE26E80) : const Color(0xFF1A1A1A))),
            if (plan.recommended) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                    color: const Color(0xFFE26E80), borderRadius: BorderRadius.circular(10)),
                child: const Text('POPULAR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
              ),
            ],
            const Spacer(),
            RichText(
              text: TextSpan(children: [
                TextSpan(text: plan.price,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                        color: selected ? const Color(0xFFE26E80) : const Color(0xFF1A1A1A))),
                TextSpan(text: '  ${plan.period}',
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
              ]),
            ),
          ]),
          const SizedBox(height: 12),
          ...plan.features.map((f) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(children: [
              Icon(Icons.check_rounded, size: 15,
                  color: selected ? const Color(0xFFE26E80) : const Color(0xFF3DAA6E)),
              const SizedBox(width: 8),
              Text(f, style: const TextStyle(fontSize: 13, color: Color(0xFF5E5E5E))),
            ]),
          )),
        ]),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Shared widgets
// ─────────────────────────────────────────────────────────────────────────────

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner(this.message);
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEDED),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE26E80).withOpacity(0.4)),
      ),
      child: Row(children: [
        const Icon(Icons.error_outline_rounded, color: Color(0xFFE26E80), size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(message, style: const TextStyle(fontSize: 13, color: Color(0xFFE26E80)))),
      ]),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(text,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF5E5E5E)));
  }
}

class _InputField extends StatelessWidget {
  const _InputField({
    required this.controller, required this.hint,
    this.prefixIcon, this.obscureText = false,
    this.keyboardType, this.validator, this.suffixIcon,
  });
  final TextEditingController controller;
  final String hint;
  final IconData? prefixIcon;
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
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: const Color(0xFFBBBBBB)) : null,
        suffixIcon: suffixIcon != null
            ? Padding(padding: const EdgeInsets.only(right: 12), child: suffixIcon)
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1)),
        focusedErrorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}
