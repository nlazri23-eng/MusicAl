import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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

const _gymMembershipPlans = [
  _MembershipPlanData(
    name: 'Basic',
    price: '\$19',
    features: [
      'Gym access (6 AM – 10 PM)',
      'Locker room & showers',
      'Free parking',
    ],
    accentColor: Color(0xFF9E9E9E),
  ),
  _MembershipPlanData(
    name: 'Pro',
    price: '\$39',
    features: [
      '24/7 gym access',
      'Locker room & showers',
      'Free parking',
      'Unlimited group classes',
      '1 PT session per month',
    ],
    popular: true,
    accentColor: Color(0xFFD2A756),
  ),
  _MembershipPlanData(
    name: 'Premium',
    price: '\$69',
    features: [
      '24/7 gym access',
      'Locker room & showers',
      'Free parking',
      'Unlimited group classes',
      '4 PT sessions per month',
      'Nutrition consultation',
      '2 guest passes per month',
    ],
    accentColor: Color(0xFFE26E80),
  ),
];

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
  });

  final String name;
  final String initials;
  final String specialty;
  final String bio;
  final String availability;
  final Color avatarColor;
}

const _gymTrainers = [
  _TrainerData(
    name: 'Marcus Lee',
    initials: 'ML',
    specialty: 'Strength & Conditioning',
    bio: 'NASM certified · 8 yrs experience',
    availability: 'Mon – Fri',
    avatarColor: Color(0xFF1565C0),
  ),
  _TrainerData(
    name: 'Sofia Reyes',
    initials: 'SR',
    specialty: 'Yoga & Flexibility',
    bio: 'RYT 500 certified · 5 yrs experience',
    availability: 'Tue – Sat',
    avatarColor: Color(0xFFAD1457),
  ),
  _TrainerData(
    name: 'Jake Brennan',
    initials: 'JB',
    specialty: 'HIIT & Cardio',
    bio: 'ACE certified · 6 yrs experience',
    availability: 'Mon – Thu',
    avatarColor: Color(0xFF2E7D32),
  ),
  _TrainerData(
    name: 'Priya Nair',
    initials: 'PN',
    specialty: 'Nutrition & Weight Loss',
    bio: 'PN Level 2 · 4 yrs experience',
    availability: 'Wed – Sun',
    avatarColor: Color(0xFF00897B),
  ),
  _TrainerData(
    name: 'Chris Murphy',
    initials: 'CM',
    specialty: 'Powerlifting',
    bio: 'USAPL coach · 10 yrs experience',
    availability: 'Mon, Wed, Fri',
    avatarColor: Color(0xFF37474F),
  ),
  _TrainerData(
    name: 'Aisha Okafor',
    initials: 'AO',
    specialty: 'Boxing & Functional',
    bio: 'USA Boxing cert · 7 yrs experience',
    availability: 'Tue, Thu, Sat',
    avatarColor: Color(0xFF6A1B9A),
  ),
];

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

  final _notifListKey = GlobalKey<AnimatedListState>();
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

  static const _routeStops = [
    _RouteStop(name: 'Central Station', time: '08:00 AM', state: 'past'),
    _RouteStop(name: 'Market Square', time: '08:15 AM', state: 'past'),
    _RouteStop(name: 'Riverside Park', time: '08:30 AM', state: 'current'),
    _RouteStop(name: 'University Campus', time: '08:45 AM', state: 'upcoming'),
    _RouteStop(name: 'Tech Hub', time: '09:00 AM', state: 'upcoming'),
    _RouteStop(name: 'Airport Terminal', time: '09:20 AM', state: 'upcoming'),
  ];

  // ---- Helpers -------------------------------------------------------------

  List<String> _tabsForMode(String mode) {
    if (mode == 'travel') return ['Queue', 'Info', 'Connect'];
    return ['Queue', 'Promos', 'Connect'];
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
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.85,
        child: const _MembershipPlansSheet(),
      ),
    );
  }

  void _showPersonalTrainers() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.85,
        child: const _TrainersSheet(),
      ),
    );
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
                    _buildNowPlayingCard(nowPlaying),
                    const SizedBox(height: 16),
                    _buildTabBar(tabs),
                    const SizedBox(height: 16),
                    if (_selectedTab == 0) _buildQueueTab(queue),
                    if (_selectedTab == 1) _buildMiddleTab(mode),
                    if (_selectedTab == 2) _buildConnectTab(mode),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
            _buildBottomAction(mode),
          ],
        ),
      ),
    );
  }

  // ---- Now Playing card ----------------------------------------------------

  Widget _buildNowPlayingCard(Map<String, String> nowPlaying) {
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
                    const Text(
                      'Now Playing',
                      style: TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nowPlaying['title']!,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nowPlaying['artist']!,
                      style: const TextStyle(fontSize: 14, color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              value: 0.48,
              backgroundColor: Colors.white30,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1:37', style: TextStyle(fontSize: 11, color: Colors.white70)),
              Text('3:23', style: TextStyle(fontSize: 11, color: Colors.white70)),
            ],
          ),
        ],
      ),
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

  Widget _buildBottomAction(String mode) {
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

  Widget _buildQueueTab(List<_SongData> queue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientButton(
          label: 'Suggest a Song',
          onPressed: () {},
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
        ),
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

  Widget _buildMiddleTab(String mode) {
    if (mode == 'travel') return _buildInfoTab();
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

  Widget _buildConnectTab(String mode) {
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
        if (mode == 'travel') ...[
          _buildVisitWebsiteButton(),
          const SizedBox(height: 14),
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

  Widget _buildVisitWebsiteButton() {
    return Container(
      width: double.infinity,
      height: 52,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF3E0),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD2A756).withValues(alpha: 0.4)),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.language, color: Color(0xFFD2A756), size: 20),
          SizedBox(width: 10),
          Text(
            'Visit Website',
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
            subtitle: '3 PLANS AVAILABLE',
            onTap: _showMembershipPlans,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _GymInfoTile(
            icon: Icons.people_outline,
            title: 'Personal Trainers',
            subtitle: '6 ON STAFF',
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
                            'musiCAL',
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
  const _MembershipPlansSheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 12),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Membership Plans',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Available plans at this gym',
                    style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: Color(0xFFF0F0F0), shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 16, color: Color(0xFF1A1A1A)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              children: _gymMembershipPlans.map((plan) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8E8E8)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: plan.accentColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  plan.name,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: plan.accentColor,
                                  ),
                                ),
                              ),
                              if (plan.popular) ...[
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'POPULAR',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: plan.price,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                ),
                                const TextSpan(
                                  text: '/mo',
                                  style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...plan.features.map((f) => Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 1),
                              width: 18,
                              height: 18,
                              decoration: BoxDecoration(
                                color: plan.accentColor.withValues(alpha: 0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.check, size: 11, color: plan.accentColor),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                f,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF1A1A1A), height: 1.3),
                              ),
                            ),
                          ],
                        ),
                      )),
                    ],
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
  const _TrainersSheet();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.only(top: 12),
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFFE0E0E0),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Our Trainers',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                  ),
                  SizedBox(height: 2),
                  Text(
                    '6 certified professionals on staff',
                    style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(color: Color(0xFFF0F0F0), shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 16, color: Color(0xFF1A1A1A)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            itemCount: _gymTrainers.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (_, i) => _TrainerCard(trainer: _gymTrainers[i]),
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
                    const Icon(Icons.workspace_premium_rounded, size: 12, color: Color(0xFFD2A756)),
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
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(notif.emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 10),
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
