import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../models/enums.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/auth_modal.dart';

// ---------------------------------------------------------------------------
// Local data models
// ---------------------------------------------------------------------------

class _SongData {
  _SongData({
    required this.title,
    required this.artist,
    required this.votes,
    required this.albumColor,
  });

  final String title;
  final String artist;
  int votes;
  final Color albumColor;
}

class _PromoData {
  const _PromoData({
    required this.title,
    required this.description,
    required this.badge,
    required this.icon,
  });

  final String title;
  final String description;
  final String badge;
  final IconData icon;
}

class _RouteStop {
  const _RouteStop({
    required this.name,
    required this.time,
    required this.state, // 'past' | 'current' | 'upcoming'
  });

  final String name;
  final String time;
  final String state;
}

// ---------------------------------------------------------------------------
// Membership plan data
// ---------------------------------------------------------------------------

class _MembershipPlanData {
  const _MembershipPlanData({
    required this.name,
    required this.price,
    required this.features,
    this.popular = false,
    required this.accentColor,
  });

  final String name;
  final String price;
  final List<String> features;
  final bool popular;
  final Color accentColor;
}

// ---------------------------------------------------------------------------
// Trainer data
// ---------------------------------------------------------------------------

class _TrainerData {
  const _TrainerData({
    required this.name,
    required this.initials,
    required this.specialty,
    required this.bio,
    required this.availability,
    required this.avatarColor,
    this.photoBytes,
  });

  final String name;
  final String initials;
  final String specialty;
  final String bio;
  final String availability;
  final Color avatarColor;
  final Uint8List? photoBytes;
}

// ---------------------------------------------------------------------------
// Trip notification data
// ---------------------------------------------------------------------------

class _TripNotif {
  _TripNotif({required this.id, required this.emoji, required this.message, required this.timeAgo});
  final int id;
  final String emoji;
  final String message;
  final String timeAgo;
}

// ---------------------------------------------------------------------------
// Main screen
// ---------------------------------------------------------------------------

class GuestRoomScreen extends StatefulWidget {
  const GuestRoomScreen({super.key});

  @override
  State<GuestRoomScreen> createState() => _GuestRoomScreenState();
}

class _GuestRoomScreenState extends State<GuestRoomScreen> {
  int _selectedTab = 0;
  int _votedSongIndex = -1;
  bool _isPlaying = true;
  double _progressValue = 0.48;

  int _promoTypeIndex = 0;
  int _promoIconIndex = -1; // -1 = no icon
  int _promoValidityIndex = 0; // -1 = custom date
  DateTime? _promoCustomDate;
  String _cachedMode = 'cafe'; // updated on every _buildOwnerPromosTab call

  // ── Social links (Connect tab) ────────────────────────────────────────────
  List<(IconData, String, String, Color)>? _socialLinks;
  String? _menuLink = 'www.thecozybcan.com';

  // Mutable gym data — owner edits flow through to public view
  List<_MembershipPlanData> _membershipPlans = [
    _MembershipPlanData(name: 'Basic', price: '\$19', features: ['Gym access (6 AM – 10 PM)', 'Locker room & showers', 'Free parking'], accentColor: Color(0xFF9E9E9E)),
    _MembershipPlanData(name: 'Pro', price: '\$39', features: ['24/7 gym access', 'Locker room & showers', 'Free parking', 'Unlimited group classes', '1 PT session per month'], popular: true, accentColor: Color(0xFFE26E80)),
    _MembershipPlanData(name: 'Premium', price: '\$69', features: ['24/7 gym access', 'Locker room & showers', 'Free parking', 'Unlimited group classes', '4 PT sessions per month', 'Nutrition consultation', '2 guest passes per month'], accentColor: Color(0xFFE26E80)),
  ];

  List<_TrainerData> _trainersList = [
    _TrainerData(name: 'Marcus Lee',   initials: 'ML', specialty: 'Strength & Conditioning', bio: 'NASM certified · 8 yrs experience', availability: 'Mon – Fri',       avatarColor: Color(0xFF1565C0)),
    _TrainerData(name: 'Sofia Reyes',  initials: 'SR', specialty: 'Yoga & Flexibility',      bio: 'RYT 500 certified · 5 yrs experience', availability: 'Tue – Sat',    avatarColor: Color(0xFFAD1457)),
    _TrainerData(name: 'Jake Brennan', initials: 'JB', specialty: 'HIIT & Cardio',           bio: 'ACE certified · 6 yrs experience',  availability: 'Mon – Thu',       avatarColor: Color(0xFF2E7D32)),
    _TrainerData(name: 'Priya Nair',   initials: 'PN', specialty: 'Nutrition & Weight Loss', bio: 'PN Level 2 · 4 yrs experience',     availability: 'Wed – Sun',       avatarColor: Color(0xFF00897B)),
    _TrainerData(name: 'Chris Murphy', initials: 'CM', specialty: 'Powerlifting',            bio: 'USAPL coach · 10 yrs experience',   availability: 'Mon, Wed, Fri',   avatarColor: Color(0xFF37474F)),
    _TrainerData(name: 'Aisha Okafor', initials: 'AO', specialty: 'Boxing & Functional',    bio: 'USA Boxing cert · 7 yrs experience', availability: 'Tue, Thu, Sat',  avatarColor: Color(0xFF6A1B9A)),
  ];

  static const _avatarColors = [Color(0xFF1565C0), Color(0xFFAD1457), Color(0xFF2E7D32), Color(0xFF00897B), Color(0xFF37474F), Color(0xFF6A1B9A), Color(0xFFE26E80), Color(0xFFD2A756)];
  // Each link: (icon, platformLabel, handle/url, brandColor)

  static const List<(IconData, String, Color)> _linkPlatforms = [
    (Icons.language_rounded,          'Website',   Color(0xFF4A90D9)),
    (Icons.photo_camera_rounded,      'Instagram', Color(0xFFE26E80)),
    (Icons.music_note_rounded,        'TikTok',    Color(0xFF1A1A1A)),
    (Icons.facebook_rounded,          'Facebook',  Color(0xFF1877F2)),
    (Icons.smart_display_rounded,     'YouTube',   Color(0xFFFF3B30)),
    (Icons.chat_bubble_outline_rounded,'WhatsApp', Color(0xFF25D366)),
    (Icons.business_center_rounded,   'LinkedIn',  Color(0xFF0A66C2)),
    (Icons.link_rounded,              'Custom',    Color(0xFF9E9E9E)),
  ];

  // ── Per-mode icon tables ─────────────────────────────────────────────────
  static const List<(IconData, String)> _iconsCafe = [
    (Icons.free_breakfast_rounded, 'Hot Drink'),
    (Icons.cake_rounded,           'Cake'),
    (Icons.bakery_dining_rounded,  'Pastry'),
    (Icons.dinner_dining_rounded,  'Dinner'),
    (Icons.restaurant_rounded,     'Dining'),
    (Icons.fastfood_rounded,       'Fast Food'),
    (Icons.local_bar_rounded,      'Bar'),
    (Icons.percent_rounded,        'Discount'),
    (Icons.card_giftcard_rounded,  'Gift'),
    (Icons.star_rounded,           'Special'),
    (Icons.local_offer_rounded,    'Offer'),
  ];

  static const List<(IconData, String)> _iconsGym = [
    (Icons.fitness_center_rounded,   'Gym'),
    (Icons.directions_run_rounded,   'Cardio'),
    (Icons.sports_rounded,           'Sports'),
    (Icons.self_improvement_rounded, 'Yoga'),
    (Icons.spa_rounded,              'Spa'),
    (Icons.monitor_heart_rounded,    'Health'),
    (Icons.pool_rounded,             'Pool'),
    (Icons.percent_rounded,          'Discount'),
    (Icons.card_giftcard_rounded,    'Gift'),
    (Icons.star_rounded,             'Special'),
    (Icons.local_offer_rounded,      'Offer'),
  ];

  static const List<(IconData, String)> _iconsTravel = [
    (Icons.flight_rounded,          'Flight'),
    (Icons.hotel_rounded,           'Hotel'),
    (Icons.directions_bus_rounded,  'Bus'),
    (Icons.train_rounded,           'Train'),
    (Icons.beach_access_rounded,    'Beach'),
    (Icons.luggage_rounded,         'Luggage'),
    (Icons.map_rounded,             'Map'),
    (Icons.travel_explore_rounded,  'Explore'),
    (Icons.percent_rounded,         'Discount'),
    (Icons.card_giftcard_rounded,   'Gift'),
    (Icons.star_rounded,            'Special'),
  ];

  static const List<(IconData, String)> _iconsDefault = [
    (Icons.storefront_rounded,     'Store'),
    (Icons.local_offer_rounded,    'Offer'),
    (Icons.percent_rounded,        'Discount'),
    (Icons.card_giftcard_rounded,  'Gift'),
    (Icons.star_rounded,           'Special'),
    (Icons.music_note_rounded,     'Music'),
    (Icons.celebration_rounded,    'Party'),
    (Icons.emoji_events_rounded,   'Trophy'),
    (Icons.spa_rounded,            'Wellness'),
    (Icons.sell_rounded,           'Sale'),
  ];

  List<(IconData, String)> _iconTableForMode(String mode) {
    if (mode == 'cafe') return _iconsCafe;
    if (mode == 'gym') return _iconsGym;
    if (mode == 'travel') return _iconsTravel;
    return _iconsDefault;
  }

  List<(IconData, String)> get _modeIcons => _iconTableForMode(_cachedMode);

  static const _promoValidities = ['Today', '+3 days', '+1 week', '+2 weeks', '+1 month'];

  final _notifListKey = GlobalKey<AnimatedListState>();
  final _broadcastCtrl = TextEditingController();
  final _promoTitleCtrl = TextEditingController();
  final _promoDescCtrl = TextEditingController();
  final _promoCustomTypeCtrl = TextEditingController();
  final List<(String, String, String, bool, IconData?, String)> _ownerPromos = [];

  // Info tab (travel owner)
  final _stopNameCtrl = TextEditingController();
  final _stopTimeCtrl = TextEditingController();
  final _ownerNotifCtrl = TextEditingController();
  String _ownerEmoji = '';
  static const _travelEmojis = ['🚌', '📍', '🗺️', '⛅', '🌧️', '📸', '☕', '🏛️', '🎉', '⚠️', '⏱️', '🅿️', '👀'];

  @override
  void dispose() {
    _broadcastCtrl.dispose();
    _promoTitleCtrl.dispose();
    _promoDescCtrl.dispose();
    _promoCustomTypeCtrl.dispose();
    _stopNameCtrl.dispose();
    _stopTimeCtrl.dispose();
    _ownerNotifCtrl.dispose();
    super.dispose();
  }
  final List<_TripNotif> _notifications = [
    _TripNotif(id: 1, emoji: '🌦️', message: 'Weather update: Light rain expected at the next stop — grab your umbrella!', timeAgo: 'Just now'),
    _TripNotif(id: 2, emoji: '📸', message: 'Photo opportunity ahead! The bus will slow down near the castle viewpoint.', timeAgo: '2 min ago'),
    _TripNotif(id: 3, emoji: '🅿️', message: 'We are approaching the parking area. Prepare to exit from the rear doors.', timeAgo: '5 min ago'),
    _TripNotif(id: 4, emoji: '☕', message: "Rest stop in 5 minutes. You'll have 20 minutes to stretch and grab a coffee.", timeAgo: '8 min ago'),
    _TripNotif(id: 5, emoji: '👀', message: 'Look to your right — you can see the Eiffel Tower from the window!', timeAgo: '12 min ago'),
    _TripNotif(id: 6, emoji: '📍', message: "You're 5 minutes away from the Colosseum — don't miss it!", timeAgo: '15 min ago'),
  ];

  // ---- Static promo data per mode ----------------------------------------

  static const _cafePromos = [
    _PromoData(
      title: 'Happy Hour Special',
      description: '50% off all cold brews from 3–5 PM',
      badge: 'Today',
      icon: Icons.local_cafe,
    ),
    _PromoData(
      title: 'Pastry Combo Deal',
      description: 'Any pastry + coffee for just \$5.99',
      badge: 'Popular',
      icon: Icons.cake,
    ),
    _PromoData(
      title: 'Monday Blues',
      description: 'Croissants at 50% off',
      badge: 'Today',
      icon: Icons.breakfast_dining,
    ),
  ];

  static const _gymPromos = [
    _PromoData(
      title: 'Free Protein Shake',
      description: 'Complimentary shake with any workout session today',
      badge: 'Today',
      icon: Icons.sports_bar,
    ),
    _PromoData(
      title: 'Bring a Friend Free',
      description: 'Your friend works out free this week',
      badge: 'This Week',
      icon: Icons.group,
    ),
    _PromoData(
      title: 'Trainer Discount',
      description: '30% off personal training sessions',
      badge: '',
      icon: Icons.sports,
    ),
    _PromoData(
      title: 'Body Analysis Offer',
      description: 'Free body composition analysis with membership',
      badge: 'New',
      icon: Icons.monitor_heart,
    ),
  ];

  List<_RouteStop> _routeStops = [
    const _RouteStop(name: 'Central Station', time: '08:00 AM', state: 'past'),
    const _RouteStop(name: 'Market Square', time: '08:15 AM', state: 'past'),
    const _RouteStop(name: 'Riverside Park', time: '08:30 AM', state: 'current'),
    const _RouteStop(name: 'University Campus', time: '08:45 AM', state: 'upcoming'),
    const _RouteStop(name: 'Tech Hub', time: '09:00 AM', state: 'upcoming'),
    const _RouteStop(name: 'Airport Terminal', time: '09:20 AM', state: 'upcoming'),
  ];

  // ---- Helpers -------------------------------------------------------------

  List<String> _tabsForMode(String mode) {
    if (mode == 'travel') return ['Queue', 'Info', 'Connect'];
    return ['Queue', 'Promos', 'Connect'];
  }

  List<String> _promoTypesForMode(String mode) {
    if (mode == 'gym') return ['Free Trial', 'Discount', 'Package Deal', 'Offer', 'Other'];
    if (mode == 'travel') return ['Tour Deal', 'Package Offer', 'Discount', 'Flash Sale', 'Other'];
    return ['Discount', 'Happy Hour', 'Daily Deal', 'Offer', 'Other'];
  }

  String _formatDate(DateTime d) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return 'Until ${months[d.month - 1]} ${d.day}';
  }

  String get _promoValidityValue {
    if (_promoCustomDate != null) return _formatDate(_promoCustomDate!);
    return _promoValidities[_promoValidityIndex.clamp(0, _promoValidities.length - 1)];
  }

  void _showIconPicker({
    required int currentIndex,
    required void Function(int) onSelect,
    BuildContext? sheetContext,
  }) {
    final ctx = sheetContext ?? context;
    final icons = _modeIcons;
    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Choose icon',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // 5-column compact grid — icons only
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                  childAspectRatio: 1,
                ),
                itemCount: icons.length + 1,
                itemBuilder: (_, i) {
                  final isNone = i == 0;
                  final iconIdx = isNone ? -1 : i - 1;
                  final sel = currentIndex == iconIdx;
                  return GestureDetector(
                    onTap: () {
                      onSelect(iconIdx);
                      Navigator.pop(ctx);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      decoration: BoxDecoration(
                        color: sel
                            ? (isNone ? const Color(0xFFF0F0F0) : const Color(0xFFFFF8E8))
                            : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: sel
                              ? (isNone ? const Color(0xFF9E9E9E) : const Color(0xFFE26E80))
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Icon(
                        isNone ? Icons.block_rounded : icons[iconIdx].$1,
                        size: 22,
                        color: sel
                            ? (isNone ? const Color(0xFF9E9E9E) : const Color(0xFFE26E80))
                            : const Color(0xFFAAAAAA),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<DateTime?> _showCompactDatePicker(BuildContext ctx, {DateTime? initial}) async {
    DateTime selected = initial ?? DateTime.now().add(const Duration(days: 7));
    return showModalBottomSheet<DateTime>(
      context: ctx,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => StatefulBuilder(
        builder: (_, setSheet) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36, height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE0E0E0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Pick expiry date',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                  GestureDetector(
                    onTap: () => Navigator.pop(ctx),
                    child: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Theme(
                data: ThemeData(
                  colorScheme: const ColorScheme.light(
                    primary: Color(0xFFE26E80),
                    onPrimary: Colors.white,
                    surface: Colors.white,
                    onSurface: Color(0xFF1A1A1A),
                  ),
                ),
                child: CalendarDatePicker(
                  initialDate: selected,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)),
                  onDateChanged: (date) => setSheet(() => selected = date),
                ),
              ),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => Navigator.pop(ctx, selected),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Confirm — ${_formatDate(selected)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _editPromo(int index, (String, String, String, bool, IconData?, String) promo, List<String> types) {
    int typeIdx = types.indexOf(promo.$3);
    final String customPrefill;
    if (typeIdx < 0) {
      typeIdx = types.length - 1;
      customPrefill = promo.$3;
    } else {
      customPrefill = '';
    }

    int iconIdx = promo.$5 == null ? -1 : _modeIcons.indexWhere((e) => e.$1 == promo.$5);
    if (iconIdx < 0 && promo.$5 != null) iconIdx = 0;
    int validityIdx = _promoValidities.indexOf(promo.$6);
    if (validityIdx < 0) validityIdx = 0;
    DateTime? sheetCustomDate;

    final titleCtrl = TextEditingController(text: promo.$1);
    final descCtrl = TextEditingController(text: promo.$2);
    final customCtrl = TextEditingController(text: customPrefill);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SingleChildScrollView(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Edit Promotion',
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A))),
                    GestureDetector(
                      onTap: () => Navigator.pop(ctx),
                      child: Container(
                        width: 30, height: 30,
                        decoration: const BoxDecoration(
                            color: Color(0xFFF0F0F0), shape: BoxShape.circle),
                        child: const Icon(Icons.close, size: 15, color: Color(0xFF1A1A1A)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Type chips
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: List.generate(types.length, (i) {
                    final sel = typeIdx == i;
                    return GestureDetector(
                      onTap: () => setSheet(() => typeIdx = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: sel ? const Color(0xFFFFF0F2) : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sel ? const Color(0xFFE26E80) : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Text(types[i],
                            style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: sel ? const Color(0xFFE26E80) : const Color(0xFF5E5E5E))),
                      ),
                    );
                  }),
                ),
                if (typeIdx == types.length - 1) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: customCtrl,
                    style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                    decoration: InputDecoration(
                      hintText: 'Type a custom category...',
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                      filled: true, fillColor: const Color(0xFFF5F5F5),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                // Icon selector tile
                const Text('ICON', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFBBBBBB), letterSpacing: 0.8)),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _showIconPicker(
                    currentIndex: iconIdx,
                    onSelect: (idx) => setSheet(() => iconIdx = idx),
                    sheetContext: ctx,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(
                            color: iconIdx < 0 ? const Color(0xFFEEEEEE) : const Color(0xFFFFF8E8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            iconIdx < 0 ? Icons.add_rounded : _modeIcons[iconIdx].$1,
                            size: 18,
                            color: iconIdx < 0 ? const Color(0xFFBDBDBD) : const Color(0xFFE26E80),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            iconIdx < 0 ? 'No icon selected' : _modeIcons[iconIdx].$2,
                            style: TextStyle(fontSize: 14,
                                color: iconIdx < 0 ? const Color(0xFFBDBDBD) : const Color(0xFF1A1A1A),
                                fontWeight: iconIdx < 0 ? FontWeight.w400 : FontWeight.w500),
                          ),
                        ),
                        const Text('Change', style: TextStyle(fontSize: 12, color: Color(0xFFE26E80), fontWeight: FontWeight.w600)),
                        const Icon(Icons.chevron_right_rounded, size: 15, color: Color(0xFFE26E80)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // Validity chips
                const Text('VALID FOR', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFBBBBBB), letterSpacing: 0.8)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8, runSpacing: 8,
                  children: [
                    ...List.generate(_promoValidities.length, (i) {
                      final sel = validityIdx == i;
                      return GestureDetector(
                        onTap: () => setSheet(() => validityIdx = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel ? const Color(0xFFEDF6FF) : const Color(0xFFF5F5F5),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: sel ? const Color(0xFF4A90D9) : Colors.transparent, width: 1.5),
                          ),
                          child: Text(_promoValidities[i],
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                                  color: sel ? const Color(0xFF4A90D9) : const Color(0xFF5E5E5E))),
                        ),
                      );
                    }),
                    // Date picker chip (sheet-local, simulated)
                    GestureDetector(
                      onTap: () async {
                        final picked = await _showCompactDatePicker(ctx, initial: sheetCustomDate);
                        if (picked != null) setSheet(() { sheetCustomDate = picked; validityIdx = -1; });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: sheetCustomDate != null ? const Color(0xFFEDF6FF) : const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: sheetCustomDate != null ? const Color(0xFF4A90D9) : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_month_rounded, size: 13,
                                color: sheetCustomDate != null ? const Color(0xFF4A90D9) : const Color(0xFF5E5E5E)),
                            const SizedBox(width: 5),
                            Text(
                              sheetCustomDate != null ? _formatDate(sheetCustomDate!) : 'Pick date',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500,
                                  color: sheetCustomDate != null ? const Color(0xFF4A90D9) : const Color(0xFF5E5E5E)),
                            ),
                            if (sheetCustomDate != null) ...[
                              const SizedBox(width: 4),
                              GestureDetector(
                                onTap: () => setSheet(() { sheetCustomDate = null; validityIdx = 0; }),
                                child: const Icon(Icons.close_rounded, size: 13, color: Color(0xFF4A90D9)),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Title field
                TextField(
                  controller: titleCtrl,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                  decoration: InputDecoration(
                    hintText: 'Promotion title',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                    prefixIcon: const Icon(Icons.title_rounded, size: 18, color: Color(0xFFBDBDBD)),
                    filled: true, fillColor: const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  ),
                ),
                const SizedBox(height: 10),
                // Description field
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                  decoration: InputDecoration(
                    hintText: 'Description (optional)',
                    hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(bottom: 24),
                      child: Icon(Icons.description_outlined, size: 18, color: Color(0xFFBDBDBD)),
                    ),
                    filled: true, fillColor: const Color(0xFFF5F5F5),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                    contentPadding: const EdgeInsets.all(14),
                  ),
                ),
                const SizedBox(height: 16),
                // Save button
                GestureDetector(
                  onTap: () {
                    final title = titleCtrl.text.trim();
                    if (title.isEmpty) return;
                    final custom = customCtrl.text.trim();
                    final typeName = typeIdx == types.length - 1
                        ? (custom.isEmpty ? 'Other' : custom)
                        : types[typeIdx];
                    setState(() {
                      _ownerPromos[index] = (
                        title,
                        descCtrl.text.trim(),
                        typeName,
                        promo.$4,
                        iconIdx < 0 ? null : _modeIcons[iconIdx].$1,
                        sheetCustomDate != null
                            ? _formatDate(sheetCustomDate!)
                            : (validityIdx >= 0 && validityIdx < _promoValidities.length
                                ? _promoValidities[validityIdx]
                                : promo.$6),
                      );
                    });
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text('Save Changes',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      titleCtrl.dispose();
      descCtrl.dispose();
      customCtrl.dispose();
    });
  }

  String _defaultVenueName(String code) {
    const map = {
      'BEAN42': 'The Cozy Bean',
      'IRON77': 'Iron Pulse Gym',
      'BUS101': 'City Express Bus',
    };
    return map[code] ?? code;
  }

  Map<String, String> _nowPlayingForMode(String mode) {
    if (mode == 'gym') return {'title': 'Stronger', 'artist': 'YE'};
    if (mode == 'travel') return {'title': 'Emmenez-moi', 'artist': 'Charles Aznavour'};
    return {'title': 'Blinding Lights', 'artist': 'The Weeknd'};
  }

  List<_SongData> _queueForMode(String mode) {
    if (mode == 'travel') {
      return [
        _SongData(title: 'Wonderwall', artist: 'Oasis', votes: 20, albumColor: const Color(0xFF1A237E)),
        _SongData(title: 'The Moment', artist: 'Tame Impala', votes: 17, albumColor: const Color(0xFF4A148C)),
        _SongData(title: 'Come As You Are', artist: 'Nirvana', votes: 14, albumColor: const Color(0xFF1B5E20)),
        _SongData(title: 'Bitter Sweet Symphony', artist: 'The Verve', votes: 12, albumColor: const Color(0xFF880E4F)),
        _SongData(title: 'Fade Into You', artist: 'Mazzy Star', votes: 9, albumColor: const Color(0xFF37474F)),
      ];
    }
    if (mode == 'gym') {
      return [
        _SongData(title: 'POWER', artist: 'Kanye West', votes: 22, albumColor: const Color(0xFF212121)),
        _SongData(title: 'Lose Yourself', artist: 'Eminem', votes: 19, albumColor: const Color(0xFF4E342E)),
        _SongData(title: 'Eye of the Tiger', artist: 'Survivor', votes: 15, albumColor: const Color(0xFF1A237E)),
        _SongData(title: 'Till I Collapse', artist: 'Eminem', votes: 11, albumColor: const Color(0xFF263238)),
        _SongData(title: 'Sicko Mode', artist: 'Travis Scott', votes: 8, albumColor: const Color(0xFF37474F)),
      ];
    }
    return [
      _SongData(title: 'Levitating', artist: 'Dua Lipa', votes: 18, albumColor: const Color(0xFF4A90D9)),
      _SongData(title: 'Stay', artist: 'The Kid LAROI & Justin Bieber', votes: 15, albumColor: const Color(0xFF6A4C9C)),
      _SongData(title: 'Passionfruit', artist: 'Drake', votes: 12, albumColor: const Color(0xFF2E7D32)),
      _SongData(title: 'Peaches', artist: 'Justin Bieber', votes: 9, albumColor: const Color(0xFFE57373)),
      _SongData(title: 'Good 4 U', artist: 'Olivia Rodrigo', votes: 7, albumColor: const Color(0xFFEC407A)),
    ];
  }

  void _vote(int index, List<_SongData> queue) {
    setState(() {
      if (_votedSongIndex == index) {
        queue[index].votes--;
        _votedSongIndex = -1;
      } else {
        if (_votedSongIndex != -1) queue[_votedSongIndex].votes--;
        queue[index].votes++;
        _votedSongIndex = index;
      }
    });
  }

  void _showReviewSheet() {
    final auth = context.read<AuthProvider>();
    if (!auth.isAuthenticated) {
      showAuthModal(context, onSuccess: _openReviewSheet);
      return;
    }
    _openReviewSheet();
  }

  void _openReviewSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ReviewSheet(),
    );
  }

  void _showMembershipPlans() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.68,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 32,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.hardEdge,
            child: _MembershipPlansSheet(plans: _membershipPlans),
          ),
        ),
      ),
    );
  }

  void _showPersonalTrainers() {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.68,
          ),
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFF8F8F8),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.14),
                  blurRadius: 32,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.hardEdge,
            child: _TrainersSheet(trainers: _trainersList),
          ),
        ),
      ),
    );
  }

  // ── Owner form field helper ───────────────────────────────────────────────
  Widget _buildOwnerFormField(
    TextEditingController ctrl,
    String label,
    String hint, {
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF5E5E5E))),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE8E8E8)),
          ),
          child: TextField(
            controller: ctrl,
            maxLines: maxLines,
            style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle:
                  const TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  // ── Owner membership plans sheet ─────────────────────────────────────────
  void _showOwnerMembershipSheet() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.78),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 32,
                      offset: const Offset(0, 10)),
                ],
              ),
              clipBehavior: Clip.hardEdge,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                          bottom: BorderSide(color: Color(0xFFF0F0F0))),
                    ),
                    child: Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE26E80).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.card_membership_rounded,
                            color: Color(0xFFE26E80), size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Membership Plans',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1A1A))),
                            Text('Manage your plans',
                                style: TextStyle(
                                    fontSize: 12, color: Color(0xFF9E9E9E))),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            _showPlanEditSheet(null, setDialogState),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE26E80)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add_rounded,
                              size: 18, color: Color(0xFFE26E80)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                              color: Color(0xFFF5F5F5),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 15, color: Color(0xFF9E9E9E)),
                        ),
                      ),
                    ]),
                  ),
                  // Plan list
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: _membershipPlans.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final plan = _membershipPlans[i];
                        return Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: plan.popular
                                ? Border.all(
                                    color: const Color(0xFFE26E80),
                                    width: 1.5)
                                : Border.all(
                                    color: const Color(0xFFF0F0F0)),
                          ),
                          child: IntrinsicHeight(
                            child: Row(children: [
                              Container(
                                width: 5,
                                decoration: BoxDecoration(
                                  color: plan.accentColor,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(14),
                                    bottomLeft: Radius.circular(14),
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      12, 10, 4, 10),
                                  child: Row(children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Row(children: [
                                            Text(plan.name,
                                                style: const TextStyle(
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w700,
                                                    color: Color(0xFF1A1A1A))),
                                            if (plan.popular) ...[
                                              const SizedBox(width: 6),
                                              Container(
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    horizontal: 6,
                                                    vertical: 2),
                                                decoration: BoxDecoration(
                                                  gradient:
                                                      const LinearGradient(
                                                          colors: [
                                                        Color(0xFFE26E80),
                                                        Color(0xFFE26E80)
                                                      ]),
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          20),
                                                ),
                                                child: const Text('POPULAR',
                                                    style: TextStyle(
                                                        fontSize: 8,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: Colors.white,
                                                        letterSpacing: 0.5)),
                                              ),
                                            ],
                                          ]),
                                          Text('${plan.price}/mo',
                                              style: const TextStyle(
                                                  fontSize: 12,
                                                  color:
                                                      Color(0xFF9E9E9E))),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => _showPlanEditSheet(
                                          i, setDialogState),
                                      icon: const Icon(
                                          Icons.edit_rounded,
                                          size: 16),
                                      color: const Color(0xFF9E9E9E),
                                      padding: const EdgeInsets.all(6),
                                      constraints: const BoxConstraints(
                                          minWidth: 32, minHeight: 32),
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        setState(() =>
                                            _membershipPlans.removeAt(i));
                                        setDialogState(() {});
                                      },
                                      icon: const Icon(
                                          Icons.delete_outline_rounded,
                                          size: 16),
                                      color: const Color(0xFFE26E80),
                                      padding: const EdgeInsets.all(6),
                                      constraints: const BoxConstraints(
                                          minWidth: 32, minHeight: 32),
                                    ),
                                  ]),
                                ),
                              ),
                            ]),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showPlanEditSheet(int? planIndex, StateSetter setDialogState) {
    final isEdit = planIndex != null;
    final plan = isEdit ? _membershipPlans[planIndex] : null;

    final nameCtrl = TextEditingController(text: plan?.name ?? '');
    final priceCtrl = TextEditingController(text: plan?.price ?? '');
    final featuresCtrl =
        TextEditingController(text: plan?.features.join('\n') ?? '');
    var selectedColor = plan?.accentColor ?? const Color(0xFF9E9E9E);
    var isPopular = plan?.popular ?? false;

    const planAccentColors = [
      Color(0xFF9E9E9E),
      Color(0xFFE26E80),
      Color(0xFFE26E80),
      Color(0xFF4A90D9),
      Color(0xFF2E7D32),
      Color(0xFF6A1B9A),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: const BoxDecoration(
              color: Color(0xFFF8F8F8),
              borderRadius:
                  BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE0E0E0),
                        borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Row(children: [
                  Text(isEdit ? 'Edit Plan' : 'New Plan',
                      style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A))),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => Navigator.pop(sheetCtx),
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: const BoxDecoration(
                          color: Color(0xFFF0F0F0),
                          shape: BoxShape.circle),
                      child: const Icon(Icons.close,
                          size: 14, color: Color(0xFF9E9E9E)),
                    ),
                  ),
                ]),
                const SizedBox(height: 20),
                _buildOwnerFormField(
                    nameCtrl, 'Plan name', 'e.g. Basic, Pro, Premium'),
                const SizedBox(height: 12),
                _buildOwnerFormField(priceCtrl, 'Price', 'e.g. \$29'),
                const SizedBox(height: 12),
                _buildOwnerFormField(
                    featuresCtrl,
                    'Features (one per line)',
                    '24/7 gym access\nLocker room & showers',
                    maxLines: 4),
                const SizedBox(height: 16),
                const Text('Accent color',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF5E5E5E))),
                const SizedBox(height: 8),
                Row(
                  children: planAccentColors
                      .map((c) => GestureDetector(
                            onTap: () =>
                                setSheetState(() => selectedColor = c),
                            child: Container(
                              margin: const EdgeInsets.only(right: 10),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: c,
                                shape: BoxShape.circle,
                                border: selectedColor == c
                                    ? Border.all(
                                        color: const Color(0xFF1A1A1A),
                                        width: 2.5)
                                    : Border.all(
                                        color: Colors.transparent),
                                boxShadow: selectedColor == c
                                    ? [
                                        BoxShadow(
                                            color:
                                                c.withValues(alpha: 0.5),
                                            blurRadius: 6,
                                            spreadRadius: 1)
                                      ]
                                    : null,
                              ),
                            ),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 16),
                GestureDetector(
                  onTap: () =>
                      setSheetState(() => isPopular = !isPopular),
                  child: Row(children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: isPopular
                            ? const Color(0xFFE26E80)
                            : Colors.transparent,
                        border: Border.all(
                          color: isPopular
                              ? const Color(0xFFE26E80)
                              : const Color(0xFFCCCCCC),
                          width: 1.5,
                        ),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: isPopular
                          ? const Icon(Icons.check,
                              size: 13, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    const Text('Mark as most popular',
                        style: TextStyle(
                            fontSize: 13, color: Color(0xFF5E5E5E))),
                  ]),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameCtrl.text.trim().isEmpty) return;
                      final features = featuresCtrl.text
                          .trim()
                          .split('\n')
                          .where((s) => s.trim().isNotEmpty)
                          .toList();
                      final newPlan = _MembershipPlanData(
                        name: nameCtrl.text.trim(),
                        price: priceCtrl.text.trim(),
                        features: features,
                        popular: isPopular,
                        accentColor: selectedColor,
                      );
                      setState(() {
                        if (isEdit) {
                          _membershipPlans[planIndex] = newPlan;
                        } else {
                          _membershipPlans.add(newPlan);
                        }
                      });
                      setDialogState(() {});
                      Navigator.pop(sheetCtx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A1A),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      padding:
                          const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                    ),
                    child: Text(
                        isEdit ? 'Save Changes' : 'Add Plan',
                        style: const TextStyle(
                            fontWeight: FontWeight.w600, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).then((_) {
      nameCtrl.dispose();
      priceCtrl.dispose();
      featuresCtrl.dispose();
    });
  }

  // ── Owner trainers sheet ─────────────────────────────────────────────────
  void _showOwnerTrainersSheet() {
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
              const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.78),
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8F8F8),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.14),
                      blurRadius: 32,
                      offset: const Offset(0, 10)),
                ],
              ),
              clipBehavior: Clip.hardEdge,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                          bottom: BorderSide(color: Color(0xFFF0F0F0))),
                    ),
                    child: Row(children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE26E80)
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.people_rounded,
                            color: Color(0xFFE26E80), size: 20),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Personal Trainers',
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1A1A1A))),
                            Text('Manage your staff',
                                style: TextStyle(
                                    fontSize: 12,
                                    color: Color(0xFF9E9E9E))),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: () => _showTrainerEditSheet(
                            null, setDialogState),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE26E80)
                                .withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add_rounded,
                              size: 18, color: Color(0xFFE26E80)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => Navigator.pop(ctx),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: const BoxDecoration(
                              color: Color(0xFFF5F5F5),
                              shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 15, color: Color(0xFF9E9E9E)),
                        ),
                      ),
                    ]),
                  ),
                  // Trainer list
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: _trainersList.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final trainer = _trainersList[i];
                        return Container(
                          padding: const EdgeInsets.fromLTRB(
                              14, 10, 4, 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                  color:
                                      Colors.black.withValues(alpha: 0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2)),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  color: trainer.avatarColor
                                      .withValues(alpha: 0.12),
                                  borderRadius:
                                      BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(trainer.initials,
                                      style: TextStyle(
                                          color: trainer.avatarColor,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(trainer.name,
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF1A1A1A))),
                                    Text(trainer.specialty,
                                        style: const TextStyle(
                                            fontSize: 12,
                                            color: Color(0xFF9E9E9E))),
                                  ],
                                ),
                              ),
                              IconButton(
                                onPressed: () => _showTrainerEditSheet(
                                    i, setDialogState),
                                icon: const Icon(Icons.edit_rounded,
                                    size: 16),
                                color: const Color(0xFF9E9E9E),
                                padding: const EdgeInsets.all(6),
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                              ),
                              IconButton(
                                onPressed: () {
                                  setState(() =>
                                      _trainersList.removeAt(i));
                                  setDialogState(() {});
                                },
                                icon: const Icon(
                                    Icons.delete_outline_rounded,
                                    size: 16),
                                color: const Color(0xFFE26E80),
                                padding: const EdgeInsets.all(6),
                                constraints: const BoxConstraints(
                                    minWidth: 32, minHeight: 32),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showTrainerEditSheet(int? trainerIndex, StateSetter setDialogState) {
    final isEdit = trainerIndex != null;
    final trainer = isEdit ? _trainersList[trainerIndex] : null;

    final nameCtrl = TextEditingController(text: trainer?.name ?? '');
    final specialtyCtrl = TextEditingController(text: trainer?.specialty ?? '');
    final bioCtrl = TextEditingController(text: trainer?.bio ?? '');
    final availCtrl = TextEditingController(text: trainer?.availability ?? '');
    var selectedColor = trainer?.avatarColor ?? _avatarColors[0];
    Uint8List? selectedPhotoBytes = trainer?.photoBytes;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (sheetCtx, setSheetState) => Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFFF8F8F8),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 36, height: 3,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE0E0E0),
                          borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  // Title row
                  Row(children: [
                    Text(isEdit ? 'Edit Trainer' : 'New Trainer',
                        style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A))),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(sheetCtx),
                      child: Container(
                        width: 28, height: 28,
                        decoration: const BoxDecoration(
                            color: Color(0xFFF0F0F0), shape: BoxShape.circle),
                        child: const Icon(Icons.close,
                            size: 14, color: Color(0xFF9E9E9E)),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  // Photo picker
                  Center(
                    child: GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final xFile = await picker.pickImage(
                          source: ImageSource.gallery,
                          maxWidth: 400,
                          maxHeight: 400,
                          imageQuality: 85,
                        );
                        if (xFile != null) {
                          final bytes = await xFile.readAsBytes();
                          setSheetState(() => selectedPhotoBytes = bytes);
                        }
                      },
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 84,
                            height: 84,
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                              color: selectedPhotoBytes != null
                                  ? null
                                  : selectedColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(22),
                              border: Border.all(
                                  color: const Color(0xFFE8E8E8), width: 1.5),
                              image: selectedPhotoBytes != null
                                  ? DecorationImage(
                                      image: MemoryImage(selectedPhotoBytes!),
                                      fit: BoxFit.cover)
                                  : null,
                            ),
                            child: selectedPhotoBytes == null
                                ? Center(
                                    child: Text(
                                      nameCtrl.text.trim().isEmpty
                                          ? '?'
                                          : () {
                                              final parts = nameCtrl.text
                                                  .trim()
                                                  .split(' ');
                                              return parts.length >= 2
                                                  ? '${parts.first[0]}${parts.last[0]}'
                                                      .toUpperCase()
                                                  : nameCtrl.text
                                                      .trim()
                                                      .substring(
                                                          0,
                                                          nameCtrl.text
                                                              .trim()
                                                              .length
                                                              .clamp(0, 2))
                                                      .toUpperCase();
                                            }(),
                                      style: TextStyle(
                                          color: selectedColor,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold),
                                    ),
                                  )
                                : null,
                          ),
                          Positioned(
                            bottom: -4,
                            right: -4,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1A1A),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: const Color(0xFFF8F8F8), width: 2),
                              ),
                              child: const Icon(Icons.camera_alt_rounded,
                                  size: 13, color: Colors.white),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (selectedPhotoBytes != null) ...[
                    const SizedBox(height: 6),
                    Center(
                      child: GestureDetector(
                        onTap: () =>
                            setSheetState(() => selectedPhotoBytes = null),
                        child: const Text('Remove photo',
                            style: TextStyle(
                                fontSize: 12, color: Color(0xFFE26E80))),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _buildOwnerFormField(nameCtrl, 'Full name', 'e.g. Marcus Lee'),
                  const SizedBox(height: 12),
                  _buildOwnerFormField(
                      specialtyCtrl, 'Specialty', 'e.g. Strength & Conditioning'),
                  const SizedBox(height: 12),
                  _buildOwnerFormField(bioCtrl, 'Certification & experience',
                      'e.g. NASM certified · 8 yrs experience'),
                  const SizedBox(height: 12),
                  _buildOwnerFormField(availCtrl, 'Availability', 'e.g. Mon – Fri'),
                  const SizedBox(height: 16),
                  const Text('Avatar color',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF5E5E5E))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: _avatarColors
                        .map((c) => GestureDetector(
                              onTap: () =>
                                  setSheetState(() => selectedColor = c),
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: c,
                                  shape: BoxShape.circle,
                                  border: selectedColor == c
                                      ? Border.all(
                                          color: const Color(0xFF1A1A1A),
                                          width: 2.5)
                                      : Border.all(color: Colors.transparent),
                                  boxShadow: selectedColor == c
                                      ? [
                                          BoxShadow(
                                              color: c.withValues(alpha: 0.5),
                                              blurRadius: 6,
                                              spreadRadius: 1)
                                        ]
                                      : null,
                                ),
                              ),
                            ))
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (nameCtrl.text.trim().isEmpty) return;
                        final name = nameCtrl.text.trim();
                        final parts = name.split(' ');
                        final initials = parts.length >= 2
                            ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
                            : name
                                .substring(0, name.length.clamp(0, 2))
                                .toUpperCase();
                        final newTrainer = _TrainerData(
                          name: name,
                          initials: initials,
                          specialty: specialtyCtrl.text.trim(),
                          bio: bioCtrl.text.trim(),
                          availability: availCtrl.text.trim(),
                          avatarColor: selectedColor,
                          photoBytes: selectedPhotoBytes,
                        );
                        setState(() {
                          if (isEdit) {
                            _trainersList[trainerIndex] = newTrainer;
                          } else {
                            _trainersList.add(newTrainer);
                          }
                        });
                        setDialogState(() {});
                        Navigator.pop(sheetCtx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A1A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 0,
                      ),
                      child: Text(isEdit ? 'Save Changes' : 'Add Trainer',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ).then((_) {
      nameCtrl.dispose();
      specialtyCtrl.dispose();
      bioCtrl.dispose();
      availCtrl.dispose();
    });
  }

  void _removeNotif(int index) {
    if (index < 0 || index >= _notifications.length) return;
    final removed = _notifications.removeAt(index);
    _notifListKey.currentState?.removeItem(
      index,
      (ctx, anim) => _buildNotifTile(removed, anim, () {}),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {});
  }

  void _clearAllNotifs() {
    final count = _notifications.length;
    _notifications.clear();
    for (int i = count - 1; i >= 0; i--) {
      _notifListKey.currentState?.removeItem(
        i,
        (_, __) => const SizedBox.shrink(),
        duration: const Duration(milliseconds: 150),
      );
    }
    setState(() {});
  }

  Widget _buildNotifTile(_TripNotif notif, Animation<double> animation, VoidCallback onDismiss) {
    return SizeTransition(
      sizeFactor: CurvedAnimation(parent: animation, curve: Curves.easeInOut),
      child: FadeTransition(
        opacity: animation,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _NotifCard(notif: notif, onDismiss: onDismiss),
        ),
      ),
    );
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomCode = (args?['roomCode'] as String? ?? 'BEAN42').toUpperCase();
    final mode = args?['mode'] as String? ?? 'cafe';
    final venueName = args?['venueName'] as String? ?? _defaultVenueName(roomCode);
    final isOwner = args?['isOwner'] as bool? ?? false;
    final vibes = (args?['vibes'] as List?)?.cast<String>() ?? switch (mode) {
      'gym'    => ['Energetic'],
      'cafe'   => ['Chill'],
      'travel' => [],
      _        => ['Party'],
    };

    final tabs = _tabsForMode(mode);
    final queue = _queueForMode(mode);
    final nowPlaying = _nowPlayingForMode(mode);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            _Header(roomCode: roomCode, venueName: venueName),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildNowPlayingCard(nowPlaying, isOwner: isOwner),
                    const SizedBox(height: 14),
                    _buildTabBar(tabs),
                    const SizedBox(height: 16),
                    if (_selectedTab == 0) _buildQueueTab(queue, isOwner: isOwner, mode: mode, venueName: venueName, vibes: vibes),
                    if (_selectedTab == 1) _buildMiddleTab(mode, isOwner: isOwner),
                    if (_selectedTab == 2) _buildConnectTab(mode, isOwner: isOwner),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            _buildBottomAction(mode, isOwner: isOwner),
          ],
        ),
      ),
    );
  }

  // ---- Now Playing card ----------------------------------------------------

  String _formatTime(double progress) {
    const totalSecs = 203;
    final elapsed = (progress * totalSecs).round().clamp(0, totalSecs);
    final m = elapsed ~/ 60;
    final s = elapsed % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  Widget _buildNowPlayingCard(Map<String, String> nowPlaying, {bool isOwner = false}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: const Color(0xFF5A3A1A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person, color: Colors.white54, size: 42),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Now Playing',
                        style: TextStyle(fontSize: 12, color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text(nowPlaying['title']!,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 2),
                    Text(nowPlaying['artist']!,
                        style: const TextStyle(fontSize: 14, color: Colors.white70)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          IgnorePointer(
            ignoring: !isOwner,
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 3,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: isOwner ? 5 : 0),
                overlayShape: const RoundSliderOverlayShape(overlayRadius: 0),
                activeTrackColor: Colors.white,
                inactiveTrackColor: Colors.white30,
                thumbColor: Colors.white,
                overlayColor: Colors.transparent,
              ),
              child: Slider(
                value: _progressValue,
                onChanged: (v) => setState(() => _progressValue = v),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(_formatTime(_progressValue),
                    style: const TextStyle(fontSize: 11, color: Colors.white70)),
                const Text('3:23',
                    style: TextStyle(fontSize: 11, color: Colors.white70)),
              ],
            ),
          ),
          if (isOwner) ...[
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => setState(() =>
                      _progressValue = (_progressValue - 0.049).clamp(0.0, 1.0)),
                  icon: const Icon(Icons.replay_10_rounded, color: Colors.white, size: 28),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 24),
                GestureDetector(
                  onTap: () => setState(() => _isPlaying = !_isPlaying),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withValues(alpha: 0.15),
                            blurRadius: 8,
                            offset: const Offset(0, 2)),
                      ],
                    ),
                    child: Icon(
                      _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      color: const Color(0xFFE26E80),
                      size: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 24),
                IconButton(
                  onPressed: () => setState(() =>
                      _progressValue = (_progressValue + 0.049).clamp(0.0, 1.0)),
                  icon: const Icon(Icons.forward_10_rounded, color: Colors.white, size: 28),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAtmosphereRow(List<String> vibes) {
    const grad = LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]);
    return Row(
      children: [
        const Text(
          'SUGGESTED VIBE',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A),
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: vibes.map((v) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    gradient: grad,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20.5),
                    ),
                    child: ShaderMask(
                      shaderCallback: (b) => grad.createShader(b),
                      blendMode: BlendMode.srcIn,
                      child: Text(
                        v,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }

  // ---- Tab bar -------------------------------------------------------------

  Widget _buildTabBar(List<String> tabs) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: List.generate(tabs.length, (i) {
          final selected = i == _selectedTab;
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _selectedTab = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          )
                        ]
                      : null,
                ),
                child: Text(
                  tabs[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: selected ? const Color(0xFF1A1A1A) : const Color(0xFF9E9E9E),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  // ---- Fixed bottom action bar --------------------------------------------

  Widget _buildBottomAction(String mode, {bool isOwner = false}) {
    if (isOwner) return const SizedBox.shrink();
    if (_selectedTab == 2) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: GradientButton(
          label: 'Leave a Review',
          subtitle: 'SHARE YOUR EXPERIENCE',
          onPressed: _showReviewSheet,
          icon: const Icon(Icons.star_border, color: Colors.white, size: 18),
          height: 60,
        ),
      );
    }
    if (_selectedTab == 1) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: GradientButton(
          label: 'Join Loyalty Program',
          subtitle: 'UNLOCK EXCLUSIVE PERKS',
          onPressed: () {},
          icon: const Icon(Icons.card_giftcard, color: Colors.white, size: 18),
          height: 60,
        ),
      );
    }
    return const SizedBox(height: 16);
  }

  // ---- Queue tab -----------------------------------------------------------

  Widget _buildQueueTab(List<_SongData> queue, {bool isOwner = false, String mode = 'cafe', String venueName = '', List<String> vibes = const []}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isOwner) ...[
          _OwnerCard(
            icon: Icons.queue_music_rounded,
            title: 'Manage your playlist',
            onTap: () => Navigator.pushNamed(context, '/manage-playlist'),
          ),
          const SizedBox(height: 10),
          _OwnerCard(
            icon: Icons.storefront_rounded,
            title: 'Venue Dashboard',
            onTap: () => Navigator.pushNamed(context, '/business', arguments: {
              'venueName': venueName,
              'venueType': mode == 'gym'
                  ? BusinessType.gym
                  : mode == 'travel'
                      ? BusinessType.travel
                      : BusinessType.cafe,
            }),
          ),
          const SizedBox(height: 16),
        ],
        GradientButton(
          label: 'Suggest a Song',
          onPressed: () {},
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
        ),
        if (vibes.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildAtmosphereRow(vibes),
        ],
        const SizedBox(height: 20),
        const Text(
          'UP NEXT',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9E9E9E),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 10),
        ...List.generate(
          queue.length,
          (i) => _SongRow(
            rank: i + 1,
            song: queue[i],
            voted: _votedSongIndex == i,
            onVote: () => _vote(i, queue),
          ),
        ),
      ],
    );
  }

  // ---- Middle tab dispatcher -----------------------------------------------

  Widget _buildMiddleTab(String mode, {bool isOwner = false}) {
    if (mode == 'travel') return isOwner ? _buildOwnerInfoTab() : _buildInfoTab();
    if (isOwner) return _buildOwnerPromosTab(mode);
    return _buildPromosTab(mode);
  }

  // ---- Promos tab ----------------------------------------------------------

  Widget _buildPromosTab(String mode) {
    final promos = mode == 'gym' ? _gymPromos : _cafePromos;
    final iconColor = mode == 'gym' ? const Color(0xFF4CAF50) : const Color(0xFFD2A756);
    final iconBg = mode == 'gym' ? const Color(0xFFE8F5E9) : const Color(0xFFFFF3E0);

    return Column(
      children: [
        ...promos.map((p) => _PromoItem(promo: p, iconColor: iconColor, iconBg: iconBg)),
      ],
    );
  }

  // ---- Owner Info tab (travel + isOwner) -----------------------------------

  Widget _buildOwnerInfoTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── ROUTE TIMELINE label — identical to guest ─────────────────────────
        const Text(
          'ROUTE TIMELINE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9E9E9E),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),

        // ── Owner: Add Stop form ──────────────────────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Add Stop',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: _buildStopField(
                      controller: _stopNameCtrl,
                      hint: 'Stop name',
                      icon: Icons.place_rounded,
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 110,
                    child: _buildStopField(
                      controller: _stopTimeCtrl,
                      hint: '9:00 AM',
                      icon: Icons.access_time_rounded,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  final name = _stopNameCtrl.text.trim();
                  if (name.isEmpty) return;
                  final time = _stopTimeCtrl.text.trim();
                  setState(() {
                    _routeStops = [
                      ..._routeStops,
                      _RouteStop(
                        name: name,
                        time: time.isEmpty ? '--:--' : time,
                        state: 'upcoming',
                      ),
                    ];
                    _stopNameCtrl.clear();
                    _stopTimeCtrl.clear();
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 6),
                      Text(
                        'Add Stop',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // ── Stop list — same spine + content as _RouteStopRow, owner controls trailing
        ..._routeStops.asMap().entries.map((entry) {
          final i = entry.key;
          final stop = entry.value;
          final isPast = stop.state == 'past';
          final isCurrent = stop.state == 'current';
          final isLast = i == _routeStops.length - 1;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Timeline spine — pixel-identical to _RouteStopRow
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCurrent
                            ? const Color(0xFFE26E80)
                            : Colors.transparent,
                        border: Border.all(
                          color: isPast
                              ? const Color(0xFFCCCCCC)
                              : isCurrent
                                  ? const Color(0xFFE26E80)
                                  : const Color(0xFFBBBBBB),
                          width: 2,
                        ),
                      ),
                    ),
                    if (!isLast)
                      Container(
                        width: 2,
                        height: 52,
                        color: isPast
                            ? const Color(0xFFCCCCCC)
                            : const Color(0xFFE0E0E0),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              // Content — same layout as _RouteStopRow + trailing controls
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  stop.name,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: isPast
                                        ? const Color(0xFF9E9E9E)
                                        : const Color(0xFF1A1A1A),
                                    decoration: isPast
                                        ? TextDecoration.lineThrough
                                        : null,
                                  ),
                                ),
                                if (isCurrent) ...[
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFE4E8),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Next',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFE26E80),
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 3),
                            Row(
                              children: [
                                Icon(
                                  Icons.access_time,
                                  size: 12,
                                  color: isPast
                                      ? const Color(0xFFCCCCCC)
                                      : const Color(0xFF9E9E9E),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  stop.time,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isPast
                                        ? const Color(0xFFCCCCCC)
                                        : const Color(0xFF9E9E9E),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Owner controls
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!isCurrent)
                            GestureDetector(
                              onTap: () => setState(() {
                                _routeStops = _routeStops
                                    .asMap()
                                    .entries
                                    .map((e) => _RouteStop(
                                          name: e.value.name,
                                          time: e.value.time,
                                          state: e.key == i
                                              ? 'current'
                                              : e.key < i
                                                  ? 'past'
                                                  : 'upcoming',
                                        ))
                                    .toList();
                              }),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5FA),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                      color: const Color(0xFFE0E0E0)),
                                ),
                                child: const Text(
                                  'Set Current',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF9E9E9E),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(width: 6),
                          GestureDetector(
                            onTap: () => setState(() {
                              _routeStops = [..._routeStops]..removeAt(i);
                            }),
                            child: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                              color: Color(0xFFBDBDBD),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        }),

        const SizedBox(height: 28),

        // ── LIVE NOTIFICATIONS header — identical to guest ────────────────────
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'LIVE NOTIFICATIONS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            if (_notifications.isNotEmpty)
              GestureDetector(
                onTap: _clearAllNotifs,
                child: const Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE26E80),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Owner: Send Notification compose card ─────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Send Notification',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                ),
              ),
              const SizedBox(height: 10),
              // Emoji quick-pick
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  ..._travelEmojis.map((e) {
                    final selected = _ownerEmoji == e;
                    return GestureDetector(
                      onTap: () => setState(
                          () => _ownerEmoji = selected ? '' : e),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: selected
                              ? const Color(0xFFFFE4E8)
                              : const Color(0xFFF5F5FA),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? const Color(0xFFE26E80)
                                : Colors.transparent,
                          ),
                        ),
                        child:
                            Text(e, style: const TextStyle(fontSize: 18)),
                      ),
                    );
                  }),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _ownerNotifCtrl,
                maxLines: 2,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                decoration: InputDecoration(
                  hintText: 'Write a message to all guests on board...',
                  hintStyle: const TextStyle(
                      fontSize: 13, color: Color(0xFFBDBDBD)),
                  filled: true,
                  fillColor: const Color(0xFFF5F5FA),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Color(0xFFE26E80), width: 1.5)),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  final msg = _ownerNotifCtrl.text.trim();
                  if (msg.isEmpty) return;
                  final notif = _TripNotif(
                    id: DateTime.now().millisecondsSinceEpoch,
                    emoji: _ownerEmoji,
                    message: msg,
                    timeAgo: 'Just now',
                  );
                  setState(() {
                    _notifications.insert(0, notif);
                    _notifListKey.currentState?.insertItem(0);
                    _ownerNotifCtrl.clear();
                  });
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Notification sent to all guests'),
                    backgroundColor: const Color(0xFF1A1A1A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.send_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text(
                        'Send to All Guests',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // ── Notification list — identical structure to guest ──────────────────
        if (_notifications.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              children: [
                Icon(Icons.notifications_none_rounded,
                    size: 28, color: Color(0xFFBDBDBD)),
                SizedBox(height: 8),
                Text(
                  'No notifications yet',
                  style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          )
        else
          AnimatedList(
            key: _notifListKey,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            initialItemCount: _notifications.length,
            itemBuilder: (ctx, i, anim) => _buildNotifTile(
              _notifications[i],
              anim,
              () => _removeNotif(i),
            ),
          ),
      ],
    );
  }

  Widget _buildStopField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return TextField(
      controller: controller,
      style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
        prefixIcon: Icon(icon, size: 18, color: const Color(0xFF9E9E9E)),
        filled: true,
        fillColor: const Color(0xFFF5F5FA),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      ),
    );
  }

  // ---- Info tab (travel) ---------------------------------------------------

  Widget _buildInfoTab() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'ROUTE TIMELINE',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9E9E9E),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        ..._routeStops.map((stop) => _RouteStopRow(stop: stop)),
        const SizedBox(height: 28),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                    ),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: const Icon(
                    Icons.notifications_active_rounded,
                    size: 11,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'LIVE NOTIFICATIONS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1A1A1A),
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
            if (_notifications.isNotEmpty)
              GestureDetector(
                onTap: _clearAllNotifs,
                child: const Text(
                  'Clear all',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFFE26E80),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (_notifications.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              children: [
                Icon(Icons.notifications_none_rounded, size: 28, color: Color(0xFFBDBDBD)),
                SizedBox(height: 8),
                Text(
                  'No notifications yet',
                  style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          )
        else
          AnimatedList(
            key: _notifListKey,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            initialItemCount: _notifications.length,
            itemBuilder: (ctx, i, anim) => _buildNotifTile(
              _notifications[i],
              anim,
              () => _removeNotif(i),
            ),
          ),
      ],
    );
  }

  // ---- Connect tab ---------------------------------------------------------

  Widget _buildOwnerPromosTab(String mode) {
    _cachedMode = mode;
    final types = _promoTypesForMode(mode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---- Broadcast card ------------------------------------------------
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                        color: const Color(0xFFFFE4E8), borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.campaign_rounded, size: 16, color: Color(0xFFE26E80)),
                  ),
                  const SizedBox(width: 10),
                  const Text('Broadcast',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                  const Spacer(),
                  const Text('47 guests online',
                      style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _broadcastCtrl,
                maxLines: 2,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                decoration: InputDecoration(
                  hintText: 'Send a message to everyone in the room...',
                  hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                  filled: true,
                  fillColor: const Color(0xFFF5F5FA),
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () {
                  if (_broadcastCtrl.text.trim().isEmpty) return;
                  _broadcastCtrl.clear();
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Announcement sent to all guests'),
                    backgroundColor: const Color(0xFF1A1A1A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ));
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.send_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 8),
                      Text('Send to Room',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // ---- Create Promotion ----------------------------------------------
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Header ─────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                child: Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF3E0),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.local_offer_rounded,
                          size: 18, color: Color(0xFFD2A756)),
                    ),
                    const SizedBox(width: 10),
                    const Text('Create Promotion',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                  ],
                ),
              ),
              const Divider(height: 1, color: Color(0xFFF0F0F0)),

              // ── Category ───────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CATEGORY',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                            color: Color(0xFFBBBBBB), letterSpacing: 0.8)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(types.length, (i) {
                        final selected = _promoTypeIndex == i;
                        return GestureDetector(
                          onTap: () => setState(() => _promoTypeIndex = i),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFFFFF0F2) : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: selected ? const Color(0xFFE26E80) : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Text(types[i],
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    color: selected ? const Color(0xFFE26E80) : const Color(0xFF5E5E5E))),
                          ),
                        );
                      }),
                    ),
                    if (_promoTypeIndex == types.length - 1) ...[
                      const SizedBox(height: 10),
                      TextField(
                        controller: _promoCustomTypeCtrl,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                        decoration: InputDecoration(
                          hintText: 'Describe the category...',
                          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF0F0F0)),

              // ── Details ────────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('DETAILS',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                            color: Color(0xFFBBBBBB), letterSpacing: 0.8)),
                    const SizedBox(height: 10),
                    // Icon selector tile
                    GestureDetector(
                      onTap: () => _showIconPicker(
                        currentIndex: _promoIconIndex,
                        onSelect: (idx) => setState(() => _promoIconIndex = idx),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: _promoIconIndex < 0
                                    ? const Color(0xFFEEEEEE)
                                    : const Color(0xFFFFF8E8),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                _promoIconIndex < 0
                                    ? Icons.add_rounded
                                    : _modeIcons[_promoIconIndex].$1,
                                size: 20,
                                color: _promoIconIndex < 0
                                    ? const Color(0xFFBDBDBD)
                                    : const Color(0xFFE26E80),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _promoIconIndex < 0
                                    ? 'Choose an icon (optional)'
                                    : _modeIcons[_promoIconIndex].$2,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: _promoIconIndex < 0
                                      ? const Color(0xFFBDBDBD)
                                      : const Color(0xFF1A1A1A),
                                  fontWeight: _promoIconIndex < 0
                                      ? FontWeight.w400
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                            const Text('Change',
                                style: TextStyle(fontSize: 12, color: Color(0xFFE26E80), fontWeight: FontWeight.w600)),
                            const SizedBox(width: 2),
                            const Icon(Icons.chevron_right_rounded,
                                size: 16, color: Color(0xFFE26E80)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Title field
                    TextField(
                      controller: _promoTitleCtrl,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                      decoration: InputDecoration(
                        hintText: 'Promotion title',
                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                        prefixIcon: const Icon(Icons.title_rounded, size: 18, color: Color(0xFFBDBDBD)),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Description field
                    TextField(
                      controller: _promoDescCtrl,
                      maxLines: 2,
                      style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                      decoration: InputDecoration(
                        hintText: 'Description (optional)',
                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFBDBDBD)),
                        prefixIcon: const Padding(
                          padding: EdgeInsets.only(bottom: 24),
                          child: Icon(Icons.description_outlined, size: 18, color: Color(0xFFBDBDBD)),
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF5F5F5),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
                        contentPadding: const EdgeInsets.all(14),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Divider(height: 1, color: Color(0xFFF0F0F0)),

              // ── Valid For ──────────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('VALID FOR',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                            color: Color(0xFFBBBBBB), letterSpacing: 0.8)),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...List.generate(_promoValidities.length, (i) {
                          final sel = _promoValidityIndex == i && _promoCustomDate == null;
                          return GestureDetector(
                            onTap: () => setState(() {
                              _promoValidityIndex = i;
                              _promoCustomDate = null;
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: sel ? const Color(0xFFEDF6FF) : const Color(0xFFF5F5F5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: sel ? const Color(0xFF4A90D9) : Colors.transparent,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(_promoValidities[i],
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: sel ? const Color(0xFF4A90D9) : const Color(0xFF5E5E5E))),
                            ),
                          );
                        }),
                        // Custom date chip
                        GestureDetector(
                          onTap: () async {
                            final picked = await _showCompactDatePicker(context, initial: _promoCustomDate);
                            if (picked != null) {
                              setState(() {
                                _promoCustomDate = picked;
                                _promoValidityIndex = -1;
                              });
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: _promoCustomDate != null
                                  ? const Color(0xFFEDF6FF)
                                  : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: _promoCustomDate != null
                                    ? const Color(0xFF4A90D9)
                                    : Colors.transparent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.calendar_month_rounded,
                                    size: 14,
                                    color: _promoCustomDate != null
                                        ? const Color(0xFF4A90D9)
                                        : const Color(0xFF5E5E5E)),
                                const SizedBox(width: 5),
                                Text(
                                  _promoCustomDate != null
                                      ? _formatDate(_promoCustomDate!)
                                      : 'Pick date',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                      color: _promoCustomDate != null
                                          ? const Color(0xFF4A90D9)
                                          : const Color(0xFF5E5E5E)),
                                ),
                                if (_promoCustomDate != null) ...[
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () => setState(() {
                                      _promoCustomDate = null;
                                      _promoValidityIndex = 0;
                                    }),
                                    child: const Icon(Icons.close_rounded,
                                        size: 13, color: Color(0xFF4A90D9)),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ── Publish button ─────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: GestureDetector(
                  onTap: () {
                    final title = _promoTitleCtrl.text.trim();
                    if (title.isEmpty) return;
                    setState(() {
                      final customType = _promoCustomTypeCtrl.text.trim();
                      final typeName = (_promoTypeIndex == types.length - 1)
                          ? (customType.isEmpty ? 'Other' : customType)
                          : types[_promoTypeIndex];
                      _ownerPromos.insert(0, (
                        title,
                        _promoDescCtrl.text.trim(),
                        typeName,
                        true,
                        _promoIconIndex < 0 ? null : _modeIcons[_promoIconIndex].$1,
                        _promoValidityValue,
                      ));
                      _promoTitleCtrl.clear();
                      _promoDescCtrl.clear();
                      _promoCustomTypeCtrl.clear();
                      _promoTypeIndex = 0;
                      _promoIconIndex = -1;
                      _promoValidityIndex = 0;
                      _promoCustomDate = null;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.rocket_launch_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 8),
                        Text('Publish Now',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // ---- Active Promotions ---------------------------------------------
        const Text(
          'ACTIVE PROMOTIONS',
          style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Color(0xFF9E9E9E),
              letterSpacing: 1.2),
        ),
        const SizedBox(height: 12),
        if (_ownerPromos.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(14)),
            child: const Column(
              children: [
                Icon(Icons.local_offer_outlined, size: 28, color: Color(0xFFBDBDBD)),
                SizedBox(height: 8),
                Text('No active promotions',
                    style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E))),
              ],
            ),
          )
        else
          ...List.generate(_ownerPromos.length, (i) {
            final p = _ownerPromos[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                decoration: BoxDecoration(
                    color: Colors.white, borderRadius: BorderRadius.circular(14)),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: p.$5 != null ? const Color(0xFFFFF8E8) : const Color(0xFFF0F0F0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        p.$5 ?? Icons.local_offer_outlined,
                        color: p.$5 != null ? const Color(0xFFE26E80) : const Color(0xFFCCCCCC),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(p.$1,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF1A1A1A))),
                          if (p.$2.isNotEmpty)
                            Text(p.$2,
                                style: const TextStyle(
                                    fontSize: 12, color: Color(0xFF9E9E9E))),
                          const SizedBox(height: 5),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFEDF0),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(p.$3,
                                    style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFFE26E80))),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEDF6FF),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.schedule_rounded,
                                        size: 9, color: Color(0xFF4A90D9)),
                                    const SizedBox(width: 3),
                                    Text(p.$6,
                                        style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: Color(0xFF4A90D9))),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: p.$4 ? const Color(0xFFE8F8F0) : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        p.$4 ? 'Live' : 'Scheduled',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: p.$4 ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => _editPromo(i, p, types),
                      child: const Icon(Icons.edit_outlined,
                          size: 17, color: Color(0xFFBDBDBD)),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => setState(() => _ownerPromos.removeAt(i)),
                      child: const Icon(Icons.delete_outline_rounded,
                          size: 18, color: Color(0xFFBDBDBD)),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  // Lazy-init _socialLinks with mode-appropriate defaults on first load
  List<(IconData, String, String, Color)> _initSocialLinks(String mode) {
    if (mode == 'cafe') {
      return [
        (Icons.language_rounded, 'Website', 'www.thecozybcan.com', const Color(0xFF4A90D9)),
        (Icons.photo_camera_rounded, 'Instagram', '@thecozybcan', const Color(0xFFE26E80)),
        (Icons.music_note_rounded, 'TikTok', '@thecozybcan', const Color(0xFF1A1A1A)),
      ];
    }
    if (mode == 'gym') {
      return [
        (Icons.language_rounded, 'Website', 'www.ironhousegym.com', const Color(0xFF4A90D9)),
        (Icons.photo_camera_rounded, 'Instagram', '@ironhousegym', const Color(0xFFE26E80)),
      ];
    }
    if (mode == 'travel') {
      return [
        (Icons.language_rounded, 'Website', 'www.sunsetcruises.com', const Color(0xFF4A90D9)),
        (Icons.photo_camera_rounded, 'Instagram', '@sunsetcruises', const Color(0xFFE26E80)),
      ];
    }
    return [];
  }

  void _showMenuLinkSheet() {
    final ctrl = TextEditingController(text: _menuLink ?? '');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20, right: 20, top: 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                width: 36, height: 4,
                decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(2)),
              ),
            ),
            Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                      color: const Color(0xFFF5F0E8),
                      borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.restaurant_menu_rounded,
                      color: Color(0xFFD2A756), size: 20),
                ),
                const SizedBox(width: 12),
                const Text('Menu link',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A))),
              ],
            ),
            const SizedBox(height: 20),
            const Text('URL OR LINK',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                    color: Color(0xFF9E9E9E), letterSpacing: 1.1)),
            const SizedBox(height: 10),
            TextField(
              controller: ctrl,
              autofocus: true,
              style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
              decoration: InputDecoration(
                hintText: 'https://yourmenu.com',
                hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
                prefixIcon: const Icon(Icons.link_rounded,
                    color: Color(0xFFBDBDBD), size: 18),
                filled: true,
                fillColor: const Color(0xFFF7F7F7),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 14),
              ),
            ),
            const SizedBox(height: 24),
            GestureDetector(
              onTap: () {
                final val = ctrl.text.trim();
                if (val.isEmpty) return;
                setState(() => _menuLink = val);
                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(14)),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_rounded, color: Colors.white, size: 18),
                    SizedBox(width: 8),
                    Text('Save link',
                        style: TextStyle(color: Colors.white,
                            fontWeight: FontWeight.w700, fontSize: 15)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    ).then((_) => ctrl.dispose());
  }

  void _showLinkSheet({int? editIndex}) {
    final links = _socialLinks!;
    final isEdit = editIndex != null;

    int selectedPlatformIndex = isEdit
        ? _linkPlatforms.indexWhere((p) => p.$1 == links[editIndex].$1)
        : 0;
    if (selectedPlatformIndex < 0) selectedPlatformIndex = 0;

    final handleCtrl = TextEditingController(
        text: isEdit ? links[editIndex].$3 : '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final platform = _linkPlatforms[selectedPlatformIndex];
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
                left: 20, right: 20, top: 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // drag handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 20),
                    width: 36, height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE0E0E0),
                      borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: platform.$3.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12)),
                      child: Icon(platform.$1, color: platform.$3, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      isEdit ? 'Edit link' : 'Add link',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w700,
                          color: Color(0xFF1A1A1A)),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                // Platform picker
                const Text('PLATFORM',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                        color: Color(0xFF9E9E9E), letterSpacing: 1.1)),
                const SizedBox(height: 10),
                SizedBox(
                  height: 72,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _linkPlatforms.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final p = _linkPlatforms[i];
                      final selected = i == selectedPlatformIndex;
                      return GestureDetector(
                        onTap: () => setSheet(() => selectedPlatformIndex = i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 60,
                          decoration: BoxDecoration(
                            color: selected
                                ? p.$3.withValues(alpha: 0.12)
                                : const Color(0xFFF7F7F7),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? p.$3 : Colors.transparent,
                              width: 1.5),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(p.$1,
                                  color: selected ? p.$3 : const Color(0xFFBDBDBD),
                                  size: 22),
                              const SizedBox(height: 4),
                              Text(p.$2,
                                  style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w600,
                                      color: selected ? p.$3 : const Color(0xFFBDBDBD)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.center),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 20),
                // Handle / URL field
                const Text('HANDLE OR URL',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                        color: Color(0xFF9E9E9E), letterSpacing: 1.1)),
                const SizedBox(height: 10),
                TextField(
                  controller: handleCtrl,
                  autofocus: !isEdit,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                  decoration: InputDecoration(
                    hintText: selectedPlatformIndex == 0
                        ? 'https://yourwebsite.com'
                        : '@yourhandle',
                    hintStyle: const TextStyle(color: Color(0xFFBDBDBD)),
                    prefixIcon: Icon(_linkPlatforms[selectedPlatformIndex].$1,
                        color: const Color(0xFFBDBDBD), size: 18),
                    filled: true,
                    fillColor: const Color(0xFFF7F7F7),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 14),
                  ),
                ),
                const SizedBox(height: 24),
                // Save button
                GestureDetector(
                  onTap: () {
                    final handle = handleCtrl.text.trim();
                    if (handle.isEmpty) return;
                    final p = _linkPlatforms[selectedPlatformIndex];
                    final newLink = (p.$1, p.$2, handle, p.$3);
                    setState(() {
                      if (isEdit) {
                        _socialLinks![editIndex] = newLink;
                      } else {
                        _socialLinks!.add(newLink);
                      }
                    });
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                          colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                      borderRadius: BorderRadius.circular(14)),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_rounded,
                            color: Colors.white, size: 18),
                        const SizedBox(width: 8),
                        Text(isEdit ? 'Save changes' : 'Add link',
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 15)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ],
            ),
          );
        },
      ),
    ).then((_) => handleCtrl.dispose());
  }

  Widget _buildOwnerConnectTab(String mode) {
    _socialLinks ??= _initSocialLinks(mode);
    final links = _socialLinks!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Social Links section header ──────────────────────────────────────
        Row(
          children: [
            const Text(
              'SOCIAL LINKS',
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w700,
                  color: Color(0xFF9E9E9E), letterSpacing: 1.2),
            ),
            const Spacer(),
            GestureDetector(
              onTap: () => _showLinkSheet(),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                    gradient: const LinearGradient(
                        colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(20)),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 4),
                    Text('Add',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // ── Links list / empty state ─────────────────────────────────────────
        if (links.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 32),
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(14)),
                  child: const Icon(Icons.link_off_rounded,
                      color: Color(0xFFBDBDBD), size: 24),
                ),
                const SizedBox(height: 12),
                const Text('No links yet',
                    style: TextStyle(
                        fontSize: 14, fontWeight: FontWeight.w600,
                        color: Color(0xFF9E9E9E))),
                const SizedBox(height: 4),
                const Text('Tap Add to connect your first channel',
                    style: TextStyle(fontSize: 12, color: Color(0xFFBDBDBD))),
              ],
            ),
          )
        else
          Container(
            decoration: BoxDecoration(
                color: Colors.white, borderRadius: BorderRadius.circular(16)),
            child: Column(
              children: List.generate(links.length, (i) {
                final lnk = links[i];
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                                color: lnk.$4.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12)),
                            child: Icon(lnk.$1, color: lnk.$4, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(lnk.$2,
                                    style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF1A1A1A))),
                                Text(lnk.$3,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF9E9E9E))),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () => _showLinkSheet(editIndex: i),
                            child: Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                  color: const Color(0xFFF5F5F5),
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.edit_outlined,
                                  size: 15, color: Color(0xFF9E9E9E)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => setState(() => _socialLinks!.removeAt(i)),
                            child: Container(
                              width: 32, height: 32,
                              decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0F0),
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Icon(Icons.delete_outline_rounded,
                                  size: 15, color: Color(0xFFE26E80)),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (i < links.length - 1)
                      const Divider(
                          height: 1, indent: 68, endIndent: 0,
                          color: Color(0xFFF0F0F5)),
                  ],
                );
              }),
            ),
          ),

        if (mode != 'travel') ...[
          const SizedBox(height: 28),

          // ── Venue quick-actions section ──────────────────────────────────────
          Text(
            mode == 'cafe' ? 'CAFÉ TOOLS'
                : mode == 'gym' ? 'GYM TOOLS'
                : 'VENUE TOOLS',
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700,
                color: Color(0xFF9E9E9E), letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),

          if (mode == 'cafe') ...[
            _OwnerActionTile(
              icon: Icons.restaurant_menu_rounded,
              iconColor: const Color(0xFFD2A756),
              iconBg: const Color(0xFFF5F0E8),
              title: 'Menu link',
              subtitle: _menuLink ?? 'No link set',
              onTap: _showMenuLinkSheet,
            ),
          ],

          if (mode == 'gym') ...[
            Row(
              children: [
                Expanded(
                  child: _GymInfoTile(
                    icon: Icons.person_outline,
                    title: 'Membership',
                    subtitle: '${_membershipPlans.length} PLANS',
                    onTap: _showOwnerMembershipSheet,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _GymInfoTile(
                    icon: Icons.people_outline,
                    title: 'Trainers',
                    subtitle: '${_trainersList.length} ON STAFF',
                    onTap: _showOwnerTrainersSheet,
                  ),
                ),
              ],
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildConnectTab(String mode, {bool isOwner = false}) {
    if (isOwner) return _buildOwnerConnectTab(mode);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'CONNECT WITH US',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9E9E9E),
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 16),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _SocialButton(label: 'Website', icon: Icons.language, bgColor: Color(0xFFFCE8EB), iconColor: Color(0xFFE26E80)),
            _SocialButton(label: 'Instagram', icon: Icons.photo_camera, bgColor: Color(0xFFFCE8EB), iconColor: Color(0xFFE26E80)),
            _SocialButton(label: 'Facebook', icon: Icons.facebook, bgColor: Color(0xFFE3EEFF), iconColor: Color(0xFF1877F2)),
            _SocialButton(label: 'TikTok', icon: Icons.music_note, bgColor: Color(0xFFEEEEEE), iconColor: Color(0xFF333333)),
          ],
        ),
        const SizedBox(height: 24),
        if (mode == 'cafe') ...[
          _buildViewMenuButton(),
          const SizedBox(height: 14),
        ],
        if (mode == 'gym') ...[
          _buildGymInfoTiles(),
        ],
      ],
    );
  }

  Widget _buildViewMenuButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: const Color(0xFFD2A756).withValues(alpha: 0.4)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant_menu, color: Color(0xFFD2A756), size: 20),
          SizedBox(width: 10),
          Text(
            'View Menu',
            style: TextStyle(color: Color(0xFFD2A756), fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildGymInfoTiles() {
    return Row(
      children: [
        Expanded(
          child: _GymInfoTile(
            icon: Icons.person_outline,
            title: 'Membership plans',
            subtitle: '${_membershipPlans.length} PLANS AVAILABLE',
            onTap: _showMembershipPlans,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _GymInfoTile(
            icon: Icons.people_outline,
            title: 'Personal Trainers',
            subtitle: '${_trainersList.length} ON STAFF',
            onTap: _showPersonalTrainers,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Header widget
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.roomCode, required this.venueName});
  final String roomCode;
  final String venueName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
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
              Expanded(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.music_note, color: Color(0xFFE26E80), size: 13),
                        const SizedBox(width: 3),
                        ShaderMask(
                          shaderCallback: (bounds) => const LinearGradient(
                            colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                          ).createShader(bounds),
                          child: const Text(
                            'MusicAL',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      venueName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
              ),
              const Row(
                children: [
                  Icon(Icons.people_outline, size: 18, color: Color(0xFF9E9E9E)),
                  SizedBox(width: 4),
                  Text(
                    '23',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
            decoration: BoxDecoration(
              color: const Color(0xFFE8E8ED),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              roomCode,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF6E6E73),
                letterSpacing: 1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Song row
// ---------------------------------------------------------------------------

class _SongRow extends StatelessWidget {
  const _SongRow({
    required this.rank,
    required this.song,
    required this.voted,
    required this.onVote,
  });

  final int rank;
  final _SongData song;
  final bool voted;
  final VoidCallback onVote;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              child: Text(
                '$rank',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF9E9E9E),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: song.albumColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.music_note, color: Colors.white54, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    song.artist,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: onVote,
              child: Row(
                children: [
                  Icon(
                    voted ? Icons.favorite : Icons.favorite_border,
                    size: 20,
                    color: voted ? const Color(0xFFE26E80) : const Color(0xFFBDBDBD),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${song.votes}',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: voted ? const Color(0xFFE26E80) : const Color(0xFF9E9E9E),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Promo item
// ---------------------------------------------------------------------------

class _PromoItem extends StatelessWidget {
  const _PromoItem({
    required this.promo,
    required this.iconColor,
    required this.iconBg,
  });

  final _PromoData promo;
  final Color iconColor;
  final Color iconBg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(promo.icon, color: iconColor, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      promo.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    if (promo.badge.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          promo.badge,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE26E80),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  promo.description,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Route stop row (travel Info tab)
// ---------------------------------------------------------------------------

class _RouteStopRow extends StatelessWidget {
  const _RouteStopRow({required this.stop});
  final _RouteStop stop;

  @override
  Widget build(BuildContext context) {
    final isPast = stop.state == 'past';
    final isCurrent = stop.state == 'current';

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 28,
          child: Column(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCurrent ? const Color(0xFFE26E80) : Colors.transparent,
                  border: Border.all(
                    color: isPast
                        ? const Color(0xFFCCCCCC)
                        : isCurrent
                            ? const Color(0xFFE26E80)
                            : const Color(0xFFBBBBBB),
                    width: 2,
                  ),
                ),
              ),
              Container(
                width: 2,
                height: 38,
                color: isPast ? const Color(0xFFCCCCCC) : const Color(0xFFE0E0E0),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      stop.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: isPast ? const Color(0xFF9E9E9E) : const Color(0xFF1A1A1A),
                        decoration: isPast ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    if (isCurrent) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFE4E8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Next',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFE26E80),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(Icons.access_time, size: 12, color: isPast ? const Color(0xFFCCCCCC) : const Color(0xFF9E9E9E)),
                    const SizedBox(width: 4),
                    Text(
                      stop.time,
                      style: TextStyle(fontSize: 12, color: isPast ? const Color(0xFFCCCCCC) : const Color(0xFF9E9E9E)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Gym info tile
// ---------------------------------------------------------------------------

class _GymInfoTile extends StatelessWidget {
  const _GymInfoTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8F0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFD2A756).withValues(alpha: 0.5)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: const Color(0xFFD2A756), size: 22),
                const Icon(Icons.chevron_right, color: Color(0xFFD2A756), size: 18),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFD2A756),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFF9E9E9E),
                letterSpacing: 0.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Social button
// ---------------------------------------------------------------------------

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.label,
    required this.icon,
    required this.bgColor,
    required this.iconColor,
  });

  final String label;
  final IconData icon;
  final Color bgColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
          child: Icon(icon, color: iconColor, size: 26),
        ),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Owner action card (host-only, shown at top of Queue tab)
// ---------------------------------------------------------------------------

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: 52,
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3E0),
          borderRadius: BorderRadius.circular(100),
          border: Border.all(color: const Color(0xFFD2A756).withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: const Color(0xFFD2A756), size: 20),
            const SizedBox(width: 10),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFFD2A756),
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Review bottom sheet
// ---------------------------------------------------------------------------

class _ReviewSheet extends StatefulWidget {
  const _ReviewSheet();

  @override
  State<_ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<_ReviewSheet> {
  int _stars = 0;
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Leave a Review',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF0F0F0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 16, color: Color(0xFF1A1A1A)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (i) => GestureDetector(
                  onTap: () => setState(() => _stars = i + 1),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      i < _stars ? Icons.star : Icons.star_border,
                      size: 36,
                      color: i < _stars ? const Color(0xFFE26E80) : const Color(0xFFBDBDBD),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF0F0F0),
                borderRadius: BorderRadius.circular(14),
              ),
              child: TextField(
                controller: _controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  hintText: 'Tell us about your experience...',
                  hintStyle: TextStyle(color: Color(0xFFBDBDBD), fontSize: 14),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.all(16),
                ),
              ),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Submit review',
              icon: const Icon(Icons.star_border, color: Colors.white, size: 16),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Membership plans sheet
// ---------------------------------------------------------------------------

class _MembershipPlansSheet extends StatelessWidget {
  const _MembershipPlansSheet({required this.plans});
  final List<_MembershipPlanData> plans;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
          ),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE26E80).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.card_membership_rounded,
                    color: Color(0xFFE26E80), size: 20),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Membership Plans',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A))),
                    Text('Choose the plan that fits you',
                        style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 30, height: 30,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF5F5F5), shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 15, color: Color(0xFF9E9E9E)),
                ),
              ),
            ],
          ),
        ),
        // Plan cards
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: plans.map((plan) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: plan.popular
                        ? Border.all(color: const Color(0xFFE26E80), width: 1.5)
                        : Border.all(color: const Color(0xFFF0F0F0)),
                  ),
                  child: IntrinsicHeight(
                    child: Row(
                      children: [
                        // Accent left strip
                        Container(
                          width: 5,
                          decoration: BoxDecoration(
                            color: plan.accentColor,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(16),
                              bottomLeft: Radius.circular(16),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(plan.name,
                                        style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: plan.accentColor)),
                                    if (plan.popular) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 3),
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(colors: [
                                            Color(0xFFE26E80), Color(0xFFD2A756)
                                          ]),
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: const Text('POPULAR',
                                            style: TextStyle(fontSize: 9,
                                                fontWeight: FontWeight.w700,
                                                color: Colors.white,
                                                letterSpacing: 0.5)),
                                      ),
                                    ],
                                    const Spacer(),
                                    RichText(
                                      text: TextSpan(children: [
                                        TextSpan(
                                          text: plan.price,
                                          style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1A1A1A)),
                                        ),
                                        const TextSpan(
                                          text: '/mo',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF9E9E9E)),
                                        ),
                                      ]),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: plan.features.map((f) => Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle_rounded,
                                          size: 13,
                                          color: plan.accentColor),
                                      const SizedBox(width: 4),
                                      Text(f,
                                          style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF5E5E5E))),
                                    ],
                                  )).toList(),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Trainers sheet
// ---------------------------------------------------------------------------

class _TrainersSheet extends StatelessWidget {
  const _TrainersSheet({required this.trainers});
  final List<_TrainerData> trainers;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Color(0xFFF0F0F0))),
          ),
          child: Row(
            children: [
              Container(
                width: 42, height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFE26E80).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.people_rounded,
                    color: Color(0xFFE26E80), size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Personal Trainers',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700,
                            color: Color(0xFF1A1A1A))),
                    Text('${trainers.length} certified professionals on staff',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 30, height: 30,
                  decoration: const BoxDecoration(
                      color: Color(0xFFF5F5F5), shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 15, color: Color(0xFF9E9E9E)),
                ),
              ),
            ],
          ),
        ),
        // Trainer list
        Flexible(
          child: ListView.separated(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            itemCount: trainers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (_, i) => _TrainerCard(trainer: trainers[i]),
          ),
        ),
      ],
    );
  }
}

class _TrainerCard extends StatelessWidget {
  const _TrainerCard({required this.trainer});
  final _TrainerData trainer;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: trainer.avatarColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Center(
              child: Text(
                trainer.initials,
                style: TextStyle(
                  color: trainer.avatarColor,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        trainer.name,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.calendar_today_outlined, size: 10, color: Color(0xFF9E9E9E)),
                          const SizedBox(width: 3),
                          Text(
                            trainer.availability,
                            style: const TextStyle(fontSize: 10, color: Color(0xFF6E6E73)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  trainer.specialty,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.workspace_premium_rounded, size: 12, color: Color(0xFFE26E80)),
                    const SizedBox(width: 4),
                    Text(
                      trainer.bio,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Trip notification card
// ---------------------------------------------------------------------------

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.notif, required this.onDismiss});
  final _TripNotif notif;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 4,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                ),
              ),
            ),
            const SizedBox(width: 12),
            if (notif.emoji.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(notif.emoji, style: const TextStyle(fontSize: 20)),
              ),
            if (notif.emoji.isNotEmpty) const SizedBox(width: 10),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notif.message,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF1A1A1A),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif.timeAgo,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E)),
                    ),
                  ],
                ),
              ),
            ),
            GestureDetector(
              onTap: onDismiss,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Container(
                  width: 22,
                  height: 22,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF0F0F0),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 12, color: Color(0xFF9E9E9E)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Owner action tile
// ---------------------------------------------------------------------------

class _OwnerActionTile extends StatelessWidget {
  const _OwnerActionTile({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: iconBg, borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1A1A1A))),
                  Text(subtitle,
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF9E9E9E))),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded,
                size: 13, color: Color(0xFFBDBDBD)),
          ],
        ),
      ),
    );
  }
}

