import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../widgets/gradient_button.dart';

// (months, cycle label, total price, effective monthly, savings label)
const _venueSubPlans = [
  (1,  'Monthly',   21.99,  21.99, ''),
  (3,  'Quarterly', 59.99,  19.99, 'Save \$5.98'),
  (12, 'Annually',  215.99, 17.99, 'Save \$47.89'),
];

class RoomCreateScreen extends StatefulWidget {
  const RoomCreateScreen({super.key});

  @override
  State<RoomCreateScreen> createState() => _RoomCreateScreenState();
}

class _RoomCreateScreenState extends State<RoomCreateScreen> {
  int _step = 0;

  // Step 1 – venue details
  final _nameCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  BusinessType _venueType = BusinessType.cafe;
  TimeOfDay _openFrom = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _openTo = const TimeOfDay(hour: 22, minute: 0);
  bool _logoUploaded = false;
  int _picsUploaded = 0;

  // Step 2 – subscription + payment
  int _subMonths = 1;
  final _cardholderCtrl = TextEditingController();
  final _cardNumberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  final _step1Key = GlobalKey<FormState>();
  final _step2Key = GlobalKey<FormState>();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _cardholderCtrl.dispose();
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  double get _price => _venueSubPlans.firstWhere((p) => p.$1 == _subMonths).$3;

  Future<void> _pickTime(bool isOpen) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isOpen ? _openFrom : _openTo,
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFFE26E80)),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() => isOpen ? _openFrom = picked : _openTo = picked);
    }
  }

  void _next() {
    if (!_step1Key.currentState!.validate()) return;
    setState(() => _step = 1);
  }

  Future<void> _pay() async {
    if (!_step2Key.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _loading = false);
    Navigator.pushReplacementNamed(
      context,
      AppRoutes.eventRoom,
      arguments: {
        'eventTitle': _nameCtrl.text.trim(),
        'isHost': true,
        'isVenueOwner': true,
        'venueType': _venueType,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _step == 0 ? _buildStep1() : _buildStep2(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 16, 0),
      child: Row(
        children: [
          IconButton(
            onPressed: () {
              if (_step == 1) {
                setState(() => _step = 0);
              } else {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            color: const Color(0xFF1A1A1A),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _step == 0 ? 'Venue Details' : 'Subscription',
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A)),
                ),
                Text('Step ${_step + 1} of 2',
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF9E9E9E))),
              ],
            ),
          ),
          Row(
            children: List.generate(2, (i) {
              final active = i == _step;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(left: 6),
                width: active ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  gradient: active
                      ? const LinearGradient(
                          colors: [Color(0xFFE26E80), Color(0xFFD2A756)])
                      : null,
                  color: active ? null : const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  // ── Step 1: Venue details ─────────────────────────────────────────────────

  Widget _buildStep1() {
    return Form(
      key: _step1Key,
      child: Column(
        children: [
          const SizedBox(height: 16),
          _Card(
            title: 'Venue Info',
            icon: Icons.storefront_rounded,
            children: [
              _Field(
                ctrl: _nameCtrl,
                label: 'Venue name',
                hint: 'The Cozy Bean',
                icon: Icons.storefront_rounded,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              _Field(
                ctrl: _addressCtrl,
                label: 'Venue address',
                hint: '123 Main St, City',
                icon: Icons.location_on_outlined,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              _Field(
                ctrl: _phoneCtrl,
                label: 'Phone number',
                hint: '+1 (555) 000-0000',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Card(
            title: 'Business Type',
            icon: Icons.category_rounded,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  (BusinessType.cafe, 'Cafe', Icons.local_cafe_rounded),
                  (BusinessType.gym, 'Gym', Icons.fitness_center_rounded),
                  (BusinessType.travel, 'Travel Agency', Icons.flight_rounded),
                ].map((t) {
                  final sel = _venueType == t.$1;
                  return GestureDetector(
                    onTap: () => setState(() => _venueType = t.$1),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        gradient: sel
                            ? const LinearGradient(colors: [
                                Color(0xFFE26E80),
                                Color(0xFFD2A756)
                              ])
                            : null,
                        color: sel ? null : const Color(0xFFF2F2F7),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(t.$3,
                              size: 15,
                              color: sel
                                  ? Colors.white
                                  : const Color(0xFF9E9E9E)),
                          const SizedBox(width: 6),
                          Text(
                            t.$2,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: sel
                                  ? Colors.white
                                  : const Color(0xFF9E9E9E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Card(
            title: 'Media',
            icon: Icons.image_rounded,
            children: [
              _UploadTile(
                label: 'Upload logo',
                icon: Icons.image_rounded,
                uploaded: _logoUploaded,
                onTap: () => setState(() => _logoUploaded = true),
              ),
              const SizedBox(height: 10),
              _UploadTile(
                label: _picsUploaded == 0
                    ? 'Upload venue photos'
                    : '$_picsUploaded photo${_picsUploaded > 1 ? 's' : ''} selected',
                icon: Icons.photo_library_rounded,
                uploaded: _picsUploaded > 0,
                onTap: () =>
                    setState(() => _picsUploaded = (_picsUploaded % 5) + 1),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Card(
            title: 'Open Hours',
            icon: Icons.access_time_rounded,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _TimeTile(
                      label: 'Opens at',
                      time: _openFrom.format(context),
                      onTap: () => _pickTime(true),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _TimeTile(
                      label: 'Closes at',
                      time: _openTo.format(context),
                      onTap: () => _pickTime(false),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: 'Continue to Subscription',
            onPressed: _next,
            icon: const Icon(Icons.arrow_forward_rounded,
                color: Colors.white, size: 18),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }

  // ── Step 2: Subscription + payment ───────────────────────────────────────

  Widget _buildStep2(BuildContext context) {
    return Form(
      key: _step2Key,
      child: Column(
        children: [
          const SizedBox(height: 16),
          _Card(
            title: 'Choose Your Plan',
            icon: Icons.calendar_month_rounded,
            children: [
              const Text(
                'Select a billing cycle for your venue',
                style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
              ),
              const SizedBox(height: 14),
              ..._venueSubPlans.map((plan) {
                final sel = _subMonths == plan.$1;
                return GestureDetector(
                  onTap: () => setState(() => _subMonths = plan.$1),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: sel
                          ? const LinearGradient(colors: [
                              Color(0xFFE26E80),
                              Color(0xFFD2A756)
                            ])
                          : null,
                      color: sel ? null : const Color(0xFFF2F2F7),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          sel
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 20,
                          color: sel ? Colors.white : const Color(0xFF9E9E9E),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                plan.$2,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: sel ? Colors.white : const Color(0xFF1A1A1A),
                                ),
                              ),
                              Text(
                                '\$${plan.$4.toStringAsFixed(2)}/mo',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: sel ? Colors.white70 : const Color(0xFF9E9E9E),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '\$${plan.$3.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: sel ? Colors.white : const Color(0xFF1A1A1A),
                              ),
                            ),
                            if (plan.$5.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: sel
                                      ? Colors.white.withValues(alpha: 0.25)
                                      : const Color(0xFFE8F8F0),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  plan.$5,
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: sel ? Colors.white : const Color(0xFF3DAA6E),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 12),
          // Order summary
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total due',
                          style: TextStyle(
                              fontSize: 13, color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text('\$${_price.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      Text(
                        '$_subMonths month${_subMonths > 1 ? 's' : ''} · '
                        '${_nameCtrl.text.isEmpty ? 'Your Venue' : _nameCtrl.text}',
                        style: const TextStyle(
                            fontSize: 12, color: Colors.white60),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.storefront_rounded,
                    color: Colors.white30, size: 48),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _Card(
            title: 'Payment Details',
            icon: Icons.credit_card_rounded,
            children: [
              _Field(
                ctrl: _cardholderCtrl,
                label: 'Cardholder name',
                hint: 'John Doe',
                icon: Icons.person_outline_rounded,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 14),
              _Field(
                ctrl: _cardNumberCtrl,
                label: 'Card number',
                hint: '1234 5678 9012 3456',
                icon: Icons.credit_card_rounded,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  _CardFormatter(),
                  LengthLimitingTextInputFormatter(19),
                ],
                validator: (v) {
                  final d = v?.replaceAll(' ', '') ?? '';
                  return d.length < 16 ? 'Enter 16-digit number' : null;
                },
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: _Field(
                      ctrl: _expiryCtrl,
                      label: 'Expiry',
                      hint: 'MM/YY',
                      icon: Icons.date_range_rounded,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ExpiryFormatter(),
                        LengthLimitingTextInputFormatter(5),
                      ],
                      validator: (v) =>
                          v == null || v.length < 5 ? 'MM/YY' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _Field(
                      ctrl: _cvvCtrl,
                      label: 'CVV',
                      hint: '•••',
                      icon: Icons.lock_outline_rounded,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(3),
                      ],
                      validator: (v) =>
                          v == null || v.length < 3 ? '3 digits' : null,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          GradientButton(
            label: _loading
                ? 'Creating room...'
                : 'Pay \$${_price.toStringAsFixed(2)} and Create Room',
            enabled: !_loading,
            onPressed: _loading ? null : _pay,
            icon: _loading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white))
                : const Icon(Icons.storefront_rounded,
                    color: Colors.white, size: 18),
          ),
          const SizedBox(height: 10),
          const Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.lock_outline_rounded,
                    size: 12, color: Color(0xFF9E9E9E)),
                SizedBox(width: 4),
                Text('Secured with 256-bit encryption',
                    style:
                        TextStyle(fontSize: 11, color: Color(0xFF9E9E9E))),
              ],
            ),
          ),
          const SizedBox(height: 28),
        ],
      ),
    );
  }
}

// ── Shared card container ─────────────────────────────────────────────────────

class _Card extends StatelessWidget {
  const _Card({
    required this.title,
    required this.icon,
    required this.children,
  });

  final String title;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icon, size: 16, color: const Color(0xFFE26E80)),
            const SizedBox(width: 8),
            Text(title,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A))),
          ]),
          const SizedBox(height: 12),
          const Divider(height: 1, color: Color(0xFFF0F0F5)),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

// ── Form field ────────────────────────────────────────────────────────────────

class _Field extends StatelessWidget {
  const _Field({
    required this.ctrl,
    required this.label,
    required this.hint,
    required this.icon,
    this.keyboardType,
    this.obscureText = false,
    this.inputFormatters,
    this.validator,
  });

  final TextEditingController ctrl;
  final String label;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final List<TextInputFormatter>? inputFormatters;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A1A1A))),
        const SizedBox(height: 8),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          obscureText: obscureText,
          inputFormatters: inputFormatters,
          validator: validator,
          style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(fontSize: 14, color: Color(0xFFBDBDBD)),
            prefixIcon:
                Icon(icon, size: 20, color: const Color(0xFF9E9E9E)),
            filled: true,
            fillColor: const Color(0xFFF2F2F7),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
            errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE26E80))),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
            focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide:
                    const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
            contentPadding:
                const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
          ),
        ),
      ],
    );
  }
}

// ── Upload tile ───────────────────────────────────────────────────────────────

class _UploadTile extends StatelessWidget {
  const _UploadTile({
    required this.label,
    required this.icon,
    required this.uploaded,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool uploaded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: uploaded
              ? const Color(0xFFE8F8F0)
              : const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(12),
          border: uploaded
              ? Border.all(color: const Color(0xFF3DAA6E), width: 1)
              : null,
        ),
        child: Row(
          children: [
            Icon(
              uploaded ? Icons.check_circle_rounded : icon,
              size: 20,
              color: uploaded
                  ? const Color(0xFF3DAA6E)
                  : const Color(0xFF9E9E9E),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: uploaded
                      ? const Color(0xFF3DAA6E)
                      : const Color(0xFF9E9E9E),
                ),
              ),
            ),
            Icon(
              uploaded ? Icons.edit_rounded : Icons.add_rounded,
              size: 16,
              color: uploaded
                  ? const Color(0xFF3DAA6E)
                  : const Color(0xFF9E9E9E),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Time tile ─────────────────────────────────────────────────────────────────

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.label,
    required this.time,
    required this.onTap,
  });

  final String label;
  final String time;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF2F2F7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time_rounded,
                size: 16, color: Color(0xFF9E9E9E)),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        fontSize: 10, color: Color(0xFF9E9E9E))),
                Text(time,
                    style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A))),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Formatters ────────────────────────────────────────────────────────────────

class _CardFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll(' ', '');
    final buf = StringBuffer();
    for (int i = 0; i < digits.length && i < 16; i++) {
      if (i > 0 && i % 4 == 0) buf.write(' ');
      buf.write(digits[i]);
    }
    final s = buf.toString();
    return next.copyWith(
        text: s, selection: TextSelection.collapsed(offset: s.length));
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll('/', '');
    if (digits.length >= 2) {
      final s =
          '${digits.substring(0, 2)}/${digits.substring(2, min(digits.length, 4))}';
      return next.copyWith(
          text: s, selection: TextSelection.collapsed(offset: s.length));
    }
    return next;
  }
}
