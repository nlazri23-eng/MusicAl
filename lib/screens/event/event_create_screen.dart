import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../config/routes.dart';
import '../../widgets/gradient_button.dart';

// ---------------------------------------------------------------------------
// Data
// ---------------------------------------------------------------------------

class _DurationOption {
  const _DurationOption({required this.hours, required this.price});
  final int hours;
  final int price;
  String get label => '${hours}h';
  String get priceLabel => '\$$price';
}

const _durations = [
  _DurationOption(hours: 2, price: 19),
  _DurationOption(hours: 4, price: 35),
  _DurationOption(hours: 6, price: 49),
  _DurationOption(hours: 8, price: 65),
  _DurationOption(hours: 12, price: 89),
];

const _eventTypes = ['Birthday', 'Wedding', 'Corporate', 'Concert', 'Party', 'Other'];

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class EventCreateScreen extends StatefulWidget {
  const EventCreateScreen({super.key});

  @override
  State<EventCreateScreen> createState() => _EventCreateScreenState();
}

class _EventCreateScreenState extends State<EventCreateScreen> {
  int _step = 1;

  // Step 1
  final _s1Key = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  // Step 2
  final _s2Key = GlobalKey<FormState>();
  final _eventNameCtrl = TextEditingController();
  final _eventAddressCtrl = TextEditingController();
  String _eventType = 'Birthday';
  DateTime _eventDate = DateTime.now();
  TimeOfDay _startTime = const TimeOfDay(hour: 19, minute: 0);
  int _durationIndex = 1; // 4h default

  // Step 3
  final _s3Key = GlobalKey<FormState>();
  final _cardNameCtrl = TextEditingController();
  final _cardNumberCtrl = TextEditingController();
  final _expiryCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    _eventNameCtrl.dispose();
    _eventAddressCtrl.dispose();
    _cardNameCtrl.dispose();
    _cardNumberCtrl.dispose();
    _expiryCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  void _back() {
    if (_step == 1) {
      Navigator.pop(context);
    } else {
      setState(() => _step--);
    }
  }

  void _nextStep(GlobalKey<FormState> key) {
    if (!key.currentState!.validate()) return;
    setState(() => _step++);
  }

  String get _formattedDate =>
      '${_eventDate.month.toString().padLeft(2, '0')}/${_eventDate.day.toString().padLeft(2, '0')}/${_eventDate.year}';

  String get _formattedTime {
    final h = _startTime.hourOfPeriod == 0 ? 12 : _startTime.hourOfPeriod;
    final m = _startTime.minute.toString().padLeft(2, '0');
    final period = _startTime.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(0.8)),
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFE26E80),
              onPrimary: Colors.white,
              secondary: Color(0xFFD2A756),
              onSecondary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF1A1A1A),
              surfaceContainerHighest: Color(0xFFFCE4EC),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFE26E80)),
            ),
            dialogTheme: const DialogThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
            ),
          ),
          child: child!,
        ),
      ),
    );
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _startTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(0.8)),
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFE26E80),
              onPrimary: Colors.white,
              secondary: Color(0xFFD2A756),
              surface: Colors.white,
              onSurface: Color(0xFF1A1A1A),
              surfaceContainerHighest: Color(0xFFFCE4EC),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: const Color(0xFFE26E80)),
            ),
            timePickerTheme: const TimePickerThemeData(
            backgroundColor: Colors.white,
            hourMinuteShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            hourMinuteColor: Color(0xFFF5F5F5),
            hourMinuteTextColor: Color(0xFF1A1A1A),
            dayPeriodShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
            dayPeriodColor: Color(0xFFF5F5F5),
            dayPeriodTextColor: Color(0xFF1A1A1A),
            dialHandColor: Color(0xFFE26E80),
            dialBackgroundColor: Color(0xFFFCE4EC),
            dialTextColor: Color(0xFF1A1A1A),
            entryModeIconColor: Color(0xFFE26E80),
            helpTextStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9E9E9E),
              letterSpacing: 1.2,
            ),
          ),
          dialogTheme: const DialogThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(24)),
            ),
          ),
        ),
        child: child!,
        ),
      ),
    );
    if (picked != null) setState(() => _startTime = picked);
  }

  void _showDurationSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _DurationSheet(
        selected: _durationIndex,
        onSelect: (i) {
          setState(() => _durationIndex = i);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _pay() {
    if (!_s3Key.currentState!.validate()) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(
                color: Color(0xFFFCE4EC),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check, color: Color(0xFFE26E80), size: 32),
            ),
            const SizedBox(height: 16),
            const Text(
              'Event room created!',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 8),
            Text(
              'Your event "${_eventNameCtrl.text}" is live.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 24),
            GradientButton(
              label: 'Go to event room',
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(
                  context,
                  AppRoutes.eventRoom,
                  arguments: {
                    'roomCode': 'EVT001',
                    'eventTitle': _eventNameCtrl.text,
                    'isHost': true,
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: switch (_step) {
          1 => _buildStep1(),
          2 => _buildStep2(),
          _ => _buildStep3(),
        },
      ),
    );
  }

  // ---- Step 1: Sign up to host -----------------------------------------------

  Widget _buildStep1() {
    return Form(
      key: _s1Key,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _BackButton(onTap: _back),
            const SizedBox(height: 28),
            const Center(
              child: Column(
                children: [
                  _EventLogo(),
                  SizedBox(height: 12),
                  _StepBadge(step: 1),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Sign up to host',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Create your host account to set up an event room',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 28),
            const _FieldLabel('Your full name'),
            const SizedBox(height: 8),
            _FormField(
              controller: _nameCtrl,
              hint: 'Alex Johnson',
              prefixIcon: Icons.person_outline,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Email address'),
            const SizedBox(height: 8),
            _FormField(
              controller: _emailCtrl,
              hint: 'you@example.com',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Your phone number'),
            const SizedBox(height: 8),
            _FormField(
              controller: _phoneCtrl,
              hint: '+1 555-0123',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Password'),
            const SizedBox(height: 8),
            _FormField(
              controller: _passwordCtrl,
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscurePass,
              validator: (v) => v == null || v.length < 6 ? 'Min 6 characters' : null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscurePass = !_obscurePass),
                child: Icon(
                  _obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Confirm password'),
            const SizedBox(height: 8),
            _FormField(
              controller: _confirmCtrl,
              hint: '••••••••',
              prefixIcon: Icons.lock_outline,
              obscureText: _obscureConfirm,
              validator: (v) =>
                  v != _passwordCtrl.text ? 'Passwords do not match' : null,
              suffixIcon: GestureDetector(
                onTap: () => setState(() => _obscureConfirm = !_obscureConfirm),
                child: Icon(
                  _obscureConfirm ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  size: 20,
                  color: const Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: 'Continue',
              onPressed: () => _nextStep(_s1Key),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, AppRoutes.login),
              child: RichText(
                textAlign: TextAlign.center,
                text: const TextSpan(
                  text: 'Already have an account? ',
                  style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                  children: [
                    TextSpan(
                      text: 'Log in',
                      style: TextStyle(color: Color(0xFFE26E80), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ---- Step 2: Event specifics -----------------------------------------------

  Widget _buildStep2() {
    return Form(
      key: _s2Key,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _BackButton(onTap: _back),
            const SizedBox(height: 20),
            const Center(child: _StepBadge(step: 2)),
            const SizedBox(height: 16),
            const Text(
              'Event specifics',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 6),
            const Text(
              "Tell us about the event you're hosting",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 28),
            const _FieldLabel('Event name'),
            const SizedBox(height: 8),
            _FormField(
              controller: _eventNameCtrl,
              hint: "Sam's Birthday Bash",
              prefixIcon: Icons.person_outline,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Event address'),
            const SizedBox(height: 8),
            _FormField(
              controller: _eventAddressCtrl,
              hint: '123 Party St, Apt 4B',
              prefixIcon: Icons.location_on_outlined,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Event type'),
            const SizedBox(height: 8),
            _DropdownTile(
              value: _eventType,
              prefixIcon: Icons.edit_outlined,
              items: _eventTypes,
              onChanged: (v) => setState(() => _eventType = v!),
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Event date'),
            const SizedBox(height: 8),
            _TappableTile(
              prefixIcon: Icons.calendar_today_outlined,
              label: _formattedDate,
              trailingIcon: Icons.calendar_month_outlined,
              onTap: _pickDate,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Start time'),
            const SizedBox(height: 8),
            _TappableTile(
              prefixIcon: Icons.access_time_outlined,
              label: _formattedTime,
              trailingIcon: Icons.watch_later_outlined,
              onTap: _pickTime,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Room validity duration'),
            const SizedBox(height: 8),
            _TappableTile(
              prefixIcon: Icons.hourglass_empty_rounded,
              label: '${_durations[_durationIndex].hours} hours',
              trailingIcon: Icons.keyboard_arrow_down_rounded,
              onTap: _showDurationSheet,
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: 'Continue to payment',
              onPressed: () => _nextStep(_s2Key),
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  // ---- Step 3: Payment -------------------------------------------------------

  Widget _buildStep3() {
    final duration = _durations[_durationIndex];
    final dateStr =
        '${_eventDate.year}-${_eventDate.month.toString().padLeft(2, '0')}-${_eventDate.day.toString().padLeft(2, '0')}';
    final timeStr =
        '${_startTime.hour.toString().padLeft(2, '0')}:${_startTime.minute.toString().padLeft(2, '0')}';

    return Form(
      key: _s3Key,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 16),
            _BackButton(onTap: _back),
            const SizedBox(height: 20),
            const Center(child: _StepBadge(step: 3)),
            const SizedBox(height: 16),
            const Text(
              'Payment method',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Secure checkout to launch your event room',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 24),
            // Summary card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HOSTING',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Colors.white70,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _eventNameCtrl.text.isEmpty ? 'Your Event' : _eventNameCtrl.text,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_eventType • $dateStr • $timeStr • ${duration.label}',
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 14),
                  const Divider(color: Colors.white30, height: 1),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 14, color: Colors.white70)),
                      Text(
                        '\$${duration.price}.00',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const _FieldLabel('Cardholder name'),
            const SizedBox(height: 8),
            _FormField(
              controller: _cardNameCtrl,
              hint: 'Alex Johnson',
              prefixIcon: Icons.person_outline,
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 18),
            const _FieldLabel('Card number'),
            const SizedBox(height: 8),
            _FormField(
              controller: _cardNumberCtrl,
              hint: '1234 5678 9012 3456',
              prefixIcon: Icons.credit_card_outlined,
              keyboardType: TextInputType.number,
              inputFormatters: [_CardNumberFormatter()],
              validator: (v) =>
                  v == null || v.replaceAll(' ', '').length < 16 ? 'Enter a valid card number' : null,
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('Expiry date'),
                      const SizedBox(height: 8),
                      _FormField(
                        controller: _expiryCtrl,
                        hint: 'MM/YY',
                        prefixIcon: Icons.calendar_today_outlined,
                        keyboardType: TextInputType.number,
                        inputFormatters: [_ExpiryFormatter()],
                        validator: (v) => v == null || v.length < 5 ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _FieldLabel('CVV'),
                      const SizedBox(height: 8),
                      _FormField(
                        controller: _cvvCtrl,
                        hint: '123',
                        prefixIcon: Icons.lock_outline,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(4),
                        ],
                        validator: (v) =>
                            v == null || v.length < 3 ? 'Required' : null,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            GradientButton(
              label: 'Pay \$${duration.price}.00 and host event',
              onPressed: _pay,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.shield_outlined, size: 14, color: Color(0xFF9E9E9E)),
                SizedBox(width: 6),
                Text(
                  'Secured with end-to-end encryption (demo)',
                  style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Duration bottom sheet
// ---------------------------------------------------------------------------

class _DurationSheet extends StatelessWidget {
  const _DurationSheet({required this.selected, required this.onSelect});
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 36),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFFFCE4EC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.local_fire_department_rounded,
                    color: Color(0xFFE26E80), size: 16),
              ),
              const SizedBox(width: 10),
              const Text(
                'Room Availability',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          const Text(
            'How long will you host?',
            style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_durations.length, (i) {
              final d = _durations[i];
              final isSelected = i == selected;
              return GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  width: 58,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                          )
                        : null,
                    color: isSelected ? null : const Color(0xFFF0F0F0),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        d.label,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : const Color(0xFF1A1A1A),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        d.priceLabel,
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white70 : const Color(0xFF9E9E9E),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Input formatters
// ---------------------------------------------------------------------------

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll(' ', '');
    if (digits.length > 16) return old;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    final str = buffer.toString();
    return next.copyWith(
      text: str,
      selection: TextSelection.collapsed(offset: str.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue next) {
    final digits = next.text.replaceAll('/', '');
    if (digits.length > 4) return old;
    final buffer = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i == 2) buffer.write('/');
      buffer.write(digits[i]);
    }
    final str = buffer.toString();
    return next.copyWith(
      text: str,
      selection: TextSelection.collapsed(offset: str.length),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------

class _EventLogo extends StatelessWidget {
  const _EventLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: const Color(0xFFFCE4EC),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Icon(Icons.celebration_rounded, color: Color(0xFFE26E80), size: 30),
    );
  }
}

class _StepBadge extends StatelessWidget {
  const _StepBadge({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE4EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'STEP $step OF 3',
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Color(0xFFE26E80),
          letterSpacing: 1.2,
        ),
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
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF5E5E5E)),
    );
  }
}

class _FormField extends StatelessWidget {
  const _FormField({
    required this.controller,
    required this.hint,
    required this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.validator,
    this.suffixIcon,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String hint;
  final IconData prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      validator: validator,
      inputFormatters: inputFormatters,
      style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 15, color: Color(0xFFBBBBBB)),
        filled: true,
        fillColor: const Color(0xFFEEEEEE),
        prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFFBBBBBB)),
        suffixIcon: suffixIcon != null
            ? Padding(padding: const EdgeInsets.only(right: 12), child: suffixIcon)
            : null,
        suffixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1)),
        focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    );
  }
}

class _DropdownTile extends StatelessWidget {
  const _DropdownTile({
    required this.value,
    required this.prefixIcon,
    required this.items,
    required this.onChanged,
  });

  final String value;
  final IconData prefixIcon;
  final List<String> items;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFEEEEEE),
        borderRadius: BorderRadius.circular(14),
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        onChanged: onChanged,
        icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF9E9E9E)),
        decoration: InputDecoration(
          border: InputBorder.none,
          prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFFBBBBBB)),
          contentPadding: EdgeInsets.zero,
        ),
        style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
        dropdownColor: Colors.white,
        items: items
            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
            .toList(),
      ),
    );
  }
}

class _TappableTile extends StatelessWidget {
  const _TappableTile({
    required this.prefixIcon,
    required this.label,
    required this.trailingIcon,
    required this.onTap,
  });

  final IconData prefixIcon;
  final String label;
  final IconData trailingIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(prefixIcon, size: 18, color: const Color(0xFFBBBBBB)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
              ),
            ),
            Icon(trailingIcon, size: 20, color: const Color(0xFF9E9E9E)),
          ],
        ),
      ),
    );
  }
}
