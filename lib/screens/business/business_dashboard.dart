import 'package:flutter/material.dart';
import '../../config/routes.dart';
import '../../models/enums.dart';
import '../../widgets/gradient_button.dart';

class BusinessDashboard extends StatefulWidget {
  const BusinessDashboard({super.key});

  @override
  State<BusinessDashboard> createState() => _BusinessDashboardState();
}

class _BusinessDashboardState extends State<BusinessDashboard> {
  int _section = 0;
  int? _selectedBarIndex;

  // Room state
  bool _isRoomOpen = true;

  // Loyalty
  int _loyaltySection = 0; // 0=Rewards, 1=Tasks, 2=Members
  final _rewardTitleCtrl = TextEditingController();
  final _rewardDescCtrl = TextEditingController();
  final _taskCtrl = TextEditingController();
  final _taskPtsCtrl = TextEditingController();

  final List<(String, String)> _rewards = [
    ('Free Coffee', 'One free coffee after 9 visits'),
    ('10% Off Drinks', 'Valid on all beverages'),
  ];
  final List<(String, String)> _tasks = [
    ('Visit 3 times', '50 pts'),
    ('Leave a review', '30 pts'),
    ('Bring a friend', '75 pts'),
  ];

  // Settings
  final _nameCtrl = TextEditingController(text: 'The Cozy Bean');
  final _addrCtrl = TextEditingController(text: '123 Main St, New York');
  final _phoneCtrl = TextEditingController(text: '+1 (555) 123-4567');
  bool _logoUploaded = false;
  bool _photosUploaded = false;

  // Subscription
  int _renewalPeriod = 1;
  static const _venueSubPlans = [
    (1,  'Monthly',   21.99,  21.99, ''),
    (3,  'Quarterly', 59.99,  19.99, 'Save \$5.98'),
    (12, 'Annually',  215.99, 17.99, 'Save \$47.89'),
  ];

  BusinessType _venueType = BusinessType.cafe;

  // ── Venue-type helpers ────────────────────────────────────────────────────────

  String _venueTypeLabel(BusinessType t) => switch (t) {
        BusinessType.cafe => 'Café',
        BusinessType.gym => 'Gym',
        BusinessType.travel => 'Travel',
        _ => 'Venue',
      };

  IconData _venueTypeIcon(BusinessType t) => switch (t) {
        BusinessType.cafe => Icons.local_cafe_rounded,
        BusinessType.gym => Icons.fitness_center_rounded,
        BusinessType.travel => Icons.flight_rounded,
        _ => Icons.storefront_rounded,
      };

  List<String> get _sections => ['Overview', 'Room', 'Loyalty', 'Settings'];

  @override
  void dispose() {
    _rewardTitleCtrl.dispose();
    _rewardDescCtrl.dispose();
    _taskCtrl.dispose();
    _taskPtsCtrl.dispose();

    _nameCtrl.dispose();
    _addrCtrl.dispose();
    _phoneCtrl.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final venueName = (args?['eventTitle'] ?? args?['venueName']) as String? ?? _nameCtrl.text;
    _venueType = (args?['venueType'] as BusinessType?) ?? BusinessType.cafe;
    final currentTab = _section < _sections.length ? _sections[_section] : _sections.first;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, venueName),
            const SizedBox(height: 12),
            _buildSectionTabs(),
            const SizedBox(height: 4),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    const SizedBox(height: 16),
                    if (currentTab == 'Overview') _buildOverview(context),
                    if (currentTab == 'Room') _buildRoom(context),
                    if (currentTab == 'Loyalty') _buildLoyalty(),
                    if (currentTab == 'Settings') _buildSettings(context),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Header ────────────────────────────────────────────────────────────────────

  Widget _buildHeader(BuildContext context, String venueName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Row(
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
              child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18, color: Color(0xFF1A1A1A)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  venueName,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Icon(_venueTypeIcon(_venueType), size: 11, color: const Color(0xFFE26E80)),
                    const SizedBox(width: 4),
                    Text(
                      _venueTypeLabel(_venueType),
                      style: const TextStyle(fontSize: 12, color: Color(0xFFE26E80), fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _isRoomOpen ? const Color(0xFF3DAA6E) : const Color(0xFFBDBDBD),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _isRoomOpen ? 'Live' : 'Closed',
                      style: TextStyle(
                        fontSize: 12,
                        color: _isRoomOpen ? const Color(0xFF3DAA6E) : const Color(0xFFBDBDBD),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: const Icon(Icons.notifications_none_rounded, size: 20, color: Color(0xFF1A1A1A)),
          ),
        ],
      ),
    );
  }

  // ── Section tabs ──────────────────────────────────────────────────────────────

  Widget _buildSectionTabs() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _sections.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final selected = i == _section;
          return GestureDetector(
            onTap: () => setState(() => _section = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)])
                    : null,
                color: selected ? null : Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: selected ? null : Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: Text(
                _sections[i],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                  color: selected ? Colors.white : const Color(0xFF9E9E9E),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Overview ──────────────────────────────────────────────────────────────────

  Widget _buildOverview(BuildContext context) {
    // Visitor metrics (FR 117–119, 122)
    const visitorStats = [
      ('Total Visitors', '1,247', Icons.groups_rounded, Color(0xFF4A90D9)),
      ('Unique Visitors', '892', Icons.person_rounded, Color(0xFF3DAA6E)),
      ('Returning', '355', Icons.replay_rounded, Color(0xFFD2A756)),
      ('Avg. Time Spent', '48 min', Icons.timer_rounded, Color(0xFFE26E80)),
    ];

    // 7-day chart data
    const chartData = [28, 45, 32, 62, 50, 48, 47];
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const maxVal = 62;

    // Peak hours (FR 120)
    const peakHours = [
      ('Morning', '8–12', 35),
      ('Afternoon', '12–4', 72),
      ('Evening', '4–8', 95),
      ('Night', '8–12', 48),
    ];
    const peakMax = 95;

    // Customer engagement (FR 121)
    const engagement = [
      ('Song Votes', '1,840', Icons.thumb_up_rounded, Color(0xFF4A90D9)),
      ('Suggestions', '312', Icons.queue_music_rounded, Color(0xFFE26E80)),
    ];

    // Top songs (FR 124)
    const topSongs = [
      ('Blinding Lights', 'The Weeknd', 42),
      ('Levitating', 'Dua Lipa', 38),
      ('Stay', 'The Kid LAROI', 29),
    ];

    // Star distribution (FR 125)
    const starDist = [68, 22, 7, 2, 1]; // 5★ → 1★

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Room status banner ──────────────────────────────────────────────────
        GestureDetector(
          onTap: () => setState(() => _section = 1),
          child: Container(
            decoration: BoxDecoration(
              color: _isRoomOpen ? const Color(0xFFE8F8F0) : const Color(0xFFF5F5FA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _isRoomOpen
                    ? const Color(0xFF3DAA6E).withValues(alpha: 0.3)
                    : const Color(0xFFE0E0E0),
              ),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _isRoomOpen
                        ? const Color(0xFF3DAA6E).withValues(alpha: 0.15)
                        : const Color(0xFFEEEEEE),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    _isRoomOpen ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                    size: 20,
                    color: _isRoomOpen ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isRoomOpen ? 'Room is Live' : 'Room is Closed',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: _isRoomOpen ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E),
                        ),
                      ),
                      Text(
                        _isRoomOpen
                            ? '47 guests connected · COZY-4821'
                            : 'Tap to open your room',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                      ),
                    ],
                  ),
                ),
                _RoomToggle(
                  value: _isRoomOpen,
                  onChanged: (v) => setState(() => _isRoomOpen = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Visitor stats grid (FR 117–119, 122) ───────────────────────────────
        const _SectionLabel(label: 'Visitors'),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.1,
          children: visitorStats.map((s) {
            return Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: s.$4.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(s.$3, color: s.$4, size: 17),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(s.$2,
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                        Text(s.$1,
                            style: const TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),

        // ── 7-day visitor chart (FR 117) ────────────────────────────────────────
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Visitors — Last 7 Days',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: const Color(0xFFE8F8F0), borderRadius: BorderRadius.circular(20)),
                    child: const Text('+8% vs last week',
                        style: TextStyle(
                            fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF3DAA6E))),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 90,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(chartData.length, (i) {
                    final ratio = chartData[i] / maxVal;
                    final isToday = i == 6;
                    final isSelected = _selectedBarIndex == i;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedBarIndex = isSelected ? null : i;
                      }),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.bottomCenter,
                              child: Stack(
                                clipBehavior: Clip.none,
                                alignment: Alignment.bottomCenter,
                                children: [
                                  Container(
                                    width: 28,
                                    height: 74 * ratio,
                                    decoration: BoxDecoration(
                                      gradient: isToday
                                          ? const LinearGradient(
                                              begin: Alignment.bottomCenter,
                                              end: Alignment.topCenter,
                                              colors: [Color(0xFFE26E80), Color(0xFFD2A756)])
                                          : null,
                                      color: isToday ? null : (isSelected ? const Color(0xFFD0D0D0) : const Color(0xFFEEEEEE)),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                  if (isSelected)
                                    Positioned(
                                      bottom: 74 * ratio + 4,
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF1A1A1A),
                                          borderRadius: BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          '${chartData[i]}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            days[i],
                            style: TextStyle(
                              fontSize: 12,
                              color: isToday ? const Color(0xFFE26E80) : const Color(0xFF9E9E9E),
                              fontWeight: isToday ? FontWeight.w700 : FontWeight.normal,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Peak Hours (FR 120) ─────────────────────────────────────────────────
        const _SectionLabel(label: 'Peak Hours'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: peakHours.map((h) {
              final ratio = h.$3 / peakMax;
              final isPeak = h.$3 == peakMax;
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(h.$1,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isPeak ? FontWeight.w700 : FontWeight.w500,
                                  color: isPeak ? const Color(0xFF1A1A1A) : const Color(0xFF6E6E6E))),
                          Text(h.$2,
                              style: const TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Stack(
                          children: [
                            Container(height: 8, color: const Color(0xFFF0F0F5)),
                            FractionallySizedBox(
                              widthFactor: ratio,
                              child: Container(
                                height: 8,
                                decoration: BoxDecoration(
                                  gradient: isPeak
                                      ? const LinearGradient(
                                          colors: [Color(0xFFE26E80), Color(0xFFD2A756)])
                                      : null,
                                  color: isPeak ? null : const Color(0xFFBDBDBD),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 36,
                      child: Text(
                        '${h.$3}%',
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: isPeak ? FontWeight.w700 : FontWeight.normal,
                          color: isPeak ? const Color(0xFFE26E80) : const Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                    if (isPeak)
                      Container(
                        margin: const EdgeInsets.only(left: 6),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                            color: const Color(0xFFFFE4E8), borderRadius: BorderRadius.circular(6)),
                        child: const Text('Peak',
                            style: TextStyle(
                                fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFFE26E80))),
                      )
                    else
                      const SizedBox(width: 38),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // ── Customer Engagement (FR 121) ────────────────────────────────────────
        const _SectionLabel(label: 'Customer Engagement'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: engagement.map((e) {
              return Expanded(
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                          color: e.$4.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(12)),
                      child: Icon(e.$3, color: e.$4, size: 20),
                    ),
                    const SizedBox(height: 8),
                    Text(e.$2,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                    const SizedBox(height: 2),
                    Text(e.$1,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // ── Music & Vibe Preferences (FR 124) ──────────────────────────────────
        const _SectionLabel(label: 'Music & Vibe Preferences'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              ...topSongs.asMap().entries.map((e) {
                final maxVotes = topSongs.first.$3;
                final ratio = e.value.$3 / maxVotes;
                final isTop = e.key == 0;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isTop ? const Color(0xFFFFE4E8) : const Color(0xFFF5F5FA),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text('${e.key + 1}',
                              style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isTop ? const Color(0xFFE26E80) : const Color(0xFF9E9E9E))),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(e.value.$1,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: isTop ? FontWeight.w700 : FontWeight.w500,
                                    color: const Color(0xFF1A1A1A))),
                            Text(e.value.$2,
                                style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E))),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 80,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: Stack(
                            children: [
                              Container(height: 6, color: const Color(0xFFF0F0F5)),
                              FractionallySizedBox(
                                widthFactor: ratio,
                                child: Container(
                                  height: 6,
                                  decoration: BoxDecoration(
                                    gradient: isTop
                                        ? const LinearGradient(
                                            colors: [Color(0xFFE26E80), Color(0xFFD2A756)])
                                        : null,
                                    color: isTop ? null : const Color(0xFFBDBDBD),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('${e.value.$3}',
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF9E9E9E))),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // ── Reviews & Ratings Summary (FR 125) ─────────────────────────────────
        const _SectionLabel(label: 'Reviews & Ratings'),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Column(
                children: [
                  const Text('4.7',
                      style: TextStyle(
                          fontSize: 40, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                  Row(
                    children: List.generate(5, (i) => Icon(
                      i < 4 ? Icons.star_rounded : Icons.star_half_rounded,
                      size: 14,
                      color: const Color(0xFFD2A756),
                    )),
                  ),
                  const SizedBox(height: 4),
                  const Text('128 reviews',
                      style: TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
                ],
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  children: List.generate(5, (i) {
                    final star = 5 - i;
                    final pct = starDist[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          Text('$star',
                              style: const TextStyle(fontSize: 11, color: Color(0xFF9E9E9E))),
                          const SizedBox(width: 2),
                          const Icon(Icons.star_rounded, size: 10, color: Color(0xFFD2A756)),
                          const SizedBox(width: 6),
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: Stack(
                                children: [
                                  Container(height: 7, color: const Color(0xFFF0F0F5)),
                                  FractionallySizedBox(
                                    widthFactor: pct / 100,
                                    child: Container(
                                      height: 7,
                                      decoration: BoxDecoration(
                                        color: star == 5
                                            ? const Color(0xFFD2A756)
                                            : star == 4
                                                ? const Color(0xFFE8C45A)
                                                : const Color(0xFFDDDDDD),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          SizedBox(
                            width: 28,
                            child: Text('$pct%',
                                style: const TextStyle(fontSize: 10, color: Color(0xFF9E9E9E))),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: () => _showReviewsSheet(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE0E0E0)),
            ),
            child: const Text(
              'Show all reviews',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
            ),
          ),
        ),
        const SizedBox(height: 16),

        // ── Quick actions ───────────────────────────────────────────────────────
        _OutlineButton(
          label: 'View Live',
          icon: Icons.storefront_rounded,
          onTap: () => Navigator.pushNamed(context, AppRoutes.venuePage,
              arguments: {'venueName': _nameCtrl.text, 'venueType': _venueType}),
        ),
      ],
    );
  }

  void _showReviewsSheet(BuildContext context) {
    // (name, stars, text, date) — sorted most-recent first
    const reviews = [
      ('Sophie Davis',  5, 'Best venue experience I\'ve had. CrowDJ is brilliant!', 'May 13, 2025'),
      ('Alex Johnson',  4, 'Great atmosphere! The music selection was amazing.',     'May 10, 2025'),
      ('Maria Chen',    5, 'Love being able to vote for songs. Will come back!',     'Apr 28, 2025'),
      ('Jake Williams', 3, 'Good vibes but the queue moves a bit slow sometimes.',   'Apr 15, 2025'),
      ('Priya Sharma',  5, 'Incredible night out. The vibe feature is so fun!',      'Apr 3, 2025'),
      ('Tom Nguyen',    4, 'Really cool concept. Playlist voting is a game changer.','Mar 22, 2025'),
      ('Lisa Park',     2, 'Sound system was a bit off that night. Hoping for better next time.', 'Mar 10, 2025'),
      ('Carlos Reyes',  5, 'Came for a birthday — staff were amazing and the app made it special.', 'Feb 28, 2025'),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(ctx).size.height * 0.85,
        decoration: const BoxDecoration(
          color: Color(0xFFF2F2F7),
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(color: const Color(0xFFDDDDDD), borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Text('All Reviews',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: const Color(0xFFF5F0E8), borderRadius: BorderRadius.circular(20)),
                    child: const Row(
                      children: [
                        Icon(Icons.star_rounded, size: 12, color: Color(0xFFD2A756)),
                        SizedBox(width: 4),
                        Text('4.7 avg', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFD2A756))),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: reviews.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(r.$1,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                              ),
                              Row(
                                children: List.generate(
                                  5,
                                  (i) => Icon(
                                    i < r.$2 ? Icons.star_rounded : Icons.star_outline_rounded,
                                    size: 14,
                                    color: i < r.$2 ? const Color(0xFFD2A756) : const Color(0xFFBDBDBD),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(r.$4,
                              style: const TextStyle(fontSize: 11, color: Color(0xFFBBBBBB))),
                          const SizedBox(height: 8),
                          Text(r.$3, style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E))),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Room ──────────────────────────────────────────────────────────────────────

  Widget _buildRoom(BuildContext context) {

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Status + QR card
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Room Status',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 2),
                        Text(
                          _isRoomOpen ? '47 guests connected' : 'No guests can join right now',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _isRoomOpen = !_isRoomOpen),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        gradient: _isRoomOpen
                            ? const LinearGradient(colors: [Color(0xFF3DAA6E), Color(0xFF2E8B57)])
                            : null,
                        color: _isRoomOpen ? null : const Color(0xFFF5F5FA),
                        borderRadius: BorderRadius.circular(20),
                        border: _isRoomOpen ? null : Border.all(color: const Color(0xFFE0E0E0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _isRoomOpen ? Icons.sensors_rounded : Icons.sensors_off_rounded,
                            size: 14,
                            color: _isRoomOpen ? Colors.white : const Color(0xFF9E9E9E),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            _isRoomOpen ? 'Live' : 'Open Room',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: _isRoomOpen ? Colors.white : const Color(0xFF9E9E9E),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 20),
                decoration: BoxDecoration(color: const Color(0xFFF5F5FA), borderRadius: BorderRadius.circular(14)),
                child: Column(
                  children: [
                    const Icon(Icons.qr_code_2_rounded, size: 120, color: Color(0xFF1A1A1A)),
                    const SizedBox(height: 12),
                    const Text('Room Code', style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
                      child: const Text(
                        'COZY-4821',
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, letterSpacing: 4, color: Color(0xFF1A1A1A)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _OutlineButton(label: 'Share', icon: Icons.share_rounded, onTap: () {})),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OutlineButton(
                      label: 'Copy',
                      icon: Icons.copy_rounded,
                      onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: const Text('Code copied to clipboard'),
                        backgroundColor: const Color(0xFF1A1A1A),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      )),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _OutlineButton(label: 'Refresh', icon: Icons.refresh_rounded, onTap: () {}, destructive: true),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }


  // ── Loyalty ───────────────────────────────────────────────────────────────────

  Widget _buildLoyalty() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header banner
        Container(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFD2A756), Color(0xFFE26E80)]),
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(18),
          child: const Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Loyalty Program',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(height: 4),
                    Text('312 active members · 8,420 points issued',
                        style: TextStyle(fontSize: 12, color: Colors.white70)),
                  ],
                ),
              ),
              Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 36),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Tier cards
        const Row(
          children: [
            Expanded(
                child: _TierCard(
                    label: 'Bronze',
                    count: '187',
                    color: Color(0xFFCD7F32),
                    icon: Icons.military_tech_rounded)),
            SizedBox(width: 10),
            Expanded(
                child: _TierCard(
                    label: 'Silver',
                    count: '95',
                    color: Color(0xFF9E9E9E),
                    icon: Icons.military_tech_rounded)),
            SizedBox(width: 10),
            Expanded(
                child: _TierCard(
                    label: 'Gold',
                    count: '30',
                    color: Color(0xFFD2A756),
                    icon: Icons.workspace_premium_rounded)),
          ],
        ),
        const SizedBox(height: 20),
        // Sub-tabs
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(4),
          child: Row(
            children: ['Rewards', 'Tasks', 'Members'].asMap().entries.map((e) {
              final selected = e.key == _loyaltySection;
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _loyaltySection = e.key),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      gradient: selected
                          ? const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)])
                          : null,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      e.value,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                        color: selected ? Colors.white : const Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 20),
        if (_loyaltySection == 0) _buildRewards(),
        if (_loyaltySection == 1) _buildTasks(),
        if (_loyaltySection == 2) _buildMembers(),
      ],
    );
  }

  Widget _buildRewards() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Reward',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 12),
              _DashField(
                  controller: _rewardTitleCtrl,
                  hint: 'Reward title (e.g. Free Coffee)',
                  icon: Icons.redeem_rounded),
              const SizedBox(height: 8),
              _DashField(
                  controller: _rewardDescCtrl,
                  hint: 'Description or conditions',
                  icon: Icons.description_outlined),
              const SizedBox(height: 12),
              GradientButton(
                label: 'Add Reward',
                onPressed: () {
                  if (_rewardTitleCtrl.text.trim().isEmpty) return;
                  setState(() {
                    _rewards.add((_rewardTitleCtrl.text.trim(), _rewardDescCtrl.text.trim()));
                    _rewardTitleCtrl.clear();
                    _rewardDescCtrl.clear();
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._rewards.asMap().entries.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: const Color(0xFFFFE4E8), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.redeem_rounded, color: Color(0xFFE26E80), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.value.$1,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                        if (e.value.$2.isNotEmpty)
                          Text(e.value.$2,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _rewards.removeAt(e.key)),
                    child: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildTasks() {
    return Column(
      children: [
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Add Task',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 12),
              _DashField(
                  controller: _taskCtrl,
                  hint: 'Task description (e.g. Visit 3 times)',
                  icon: Icons.task_alt_outlined),
              const SizedBox(height: 8),
              _DashField(
                controller: _taskPtsCtrl,
                hint: 'Points reward (e.g. 50)',
                icon: Icons.stars_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              GradientButton(
                label: 'Add Task',
                onPressed: () {
                  if (_taskCtrl.text.trim().isEmpty) return;
                  setState(() {
                    _tasks.add((_taskCtrl.text.trim(), '${_taskPtsCtrl.text.trim()} pts'));
                    _taskCtrl.clear();
                    _taskPtsCtrl.clear();
                  });
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ..._tasks.asMap().entries.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: const Color(0xFFF5F0E8), borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.task_alt_rounded, color: Color(0xFFD2A756), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.value.$1,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                        Text(e.value.$2,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _tasks.removeAt(e.key)),
                    child: const Icon(Icons.delete_outline_rounded, size: 20, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildMembers() {
    const members = [
      ('Maria Chen', '820 pts', 'Gold', Color(0xFFD2A756)),
      ('Sophie Davis', '590 pts', 'Gold', Color(0xFFD2A756)),
      ('Alex Johnson', '450 pts', 'Silver', Color(0xFF9E9E9E)),
      ('Jake Williams', '120 pts', 'Bronze', Color(0xFFCD7F32)),
      ('Luca Rossi', '75 pts', 'Bronze', Color(0xFFCD7F32)),
    ];

    return Column(
      children: [
        const Row(
          children: [
            Expanded(
                child: _SmallStatCard(
                    label: 'Total Members', value: '312', color: Color(0xFF4A90D9))),
            SizedBox(width: 10),
            Expanded(
                child: _SmallStatCard(
                    label: 'Emails Collected', value: '289', color: Color(0xFF3DAA6E))),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('Top Members',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {},
                    child: const Row(
                      children: [
                        Icon(Icons.download_rounded, size: 14, color: Color(0xFFE26E80)),
                        SizedBox(width: 4),
                        Text('Export',
                            style: TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFFE26E80))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...members.map((m) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: m.$4.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(m.$1[0],
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.bold, color: m.$4)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(m.$1,
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(m.$2,
                              style: const TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: m.$4.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(m.$3,
                                style: TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.w600, color: m.$4)),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }

  // ── Settings ──────────────────────────────────────────────────────────────────

  Widget _buildSettings(BuildContext context) {
    return Column(
      children: [
        // Venue Details
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Venue Details',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 16),
              _DashField(controller: _nameCtrl, hint: 'Venue name', icon: Icons.storefront_outlined),
              const SizedBox(height: 12),
              _DashField(controller: _addrCtrl, hint: 'Address', icon: Icons.location_on_outlined),
              const SizedBox(height: 12),
              _DashField(
                  controller: _phoneCtrl,
                  hint: 'Phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Media
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Media',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 16),
              _DashUploadTile(
                  label: 'Venue Logo',
                  icon: Icons.store_mall_directory_outlined,
                  uploaded: _logoUploaded,
                  onTap: () => setState(() => _logoUploaded = !_logoUploaded)),
              const SizedBox(height: 10),
              _DashUploadTile(
                  label: 'Venue Photos',
                  icon: Icons.photo_library_outlined,
                  uploaded: _photosUploaded,
                  onTap: () => setState(() => _photosUploaded = !_photosUploaded)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Subscription banner
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('musicAL',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20)),
                    child: const Text('ACTIVE',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 0.5)),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text('Current Plan — \$21.99/mo',
                  style: TextStyle(fontSize: 14, color: Colors.white70)),
              const SizedBox(height: 4),
              const Text('Renews on June 4, 2026',
                  style: TextStyle(fontSize: 12, color: Colors.white38)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Renew Plan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 14),
              ..._venueSubPlans.map((plan) {
                final selected = _renewalPeriod == plan.$1;
                return GestureDetector(
                  onTap: () => setState(() => _renewalPeriod = plan.$1),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: selected ? const Color(0xFFFFE4E8) : const Color(0xFFF5F5FA),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: selected ? const Color(0xFFE26E80) : Colors.transparent,
                            width: 1.5),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected ? const Color(0xFFE26E80) : Colors.transparent,
                              border: Border.all(
                                  color: selected ? const Color(0xFFE26E80) : const Color(0xFFBDBDBD),
                                  width: 2),
                            ),
                            child: selected ? const Icon(Icons.check, size: 12, color: Colors.white) : null,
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
                                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                                      color: const Color(0xFF1A1A1A)),
                                ),
                                Text(
                                  '\$${plan.$4.toStringAsFixed(2)}/mo',
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                                ),
                              ],
                            ),
                          ),
                          if (plan.$5.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                  color: const Color(0xFFE8F8F0),
                                  borderRadius: BorderRadius.circular(20)),
                              child: Text(plan.$5,
                                  style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF3DAA6E))),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Text('\$${plan.$3.toStringAsFixed(2)}',
                              style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: selected ? const Color(0xFFE26E80) : const Color(0xFF1A1A1A))),
                        ],
                      ),
                    ),
                  ),
                );
              }),
              const SizedBox(height: 8),
              GradientButton(
                label: 'Renew Subscription',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: const Text('Subscription renewed successfully!'),
                    backgroundColor: const Color(0xFF1A1A1A),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ));
                },
                icon: const Icon(Icons.credit_card_rounded, color: Colors.white, size: 18),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ── Shared helpers ────────────────────────────────────────────────────────────

class _RoomToggle extends StatelessWidget {
  const _RoomToggle({required this.value, required this.onChanged});
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 52,
        height: 28,
        decoration: BoxDecoration(
          color: value ? const Color(0xFF3DAA6E) : const Color(0xFFDDDDDD),
          borderRadius: BorderRadius.circular(14),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 22,
            height: 22,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({required this.label, required this.count, required this.color, required this.icon});
  final String label;
  final String count;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 6),
          Text(count,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _SmallStatCard extends StatelessWidget {
  const _SmallStatCard({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
        ],
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.destructive = false,
  });
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? const Color(0xFFE26E80) : const Color(0xFF1A1A1A);
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashUploadTile extends StatelessWidget {
  const _DashUploadTile({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: uploaded ? const Color(0xFFE8F8F0) : const Color(0xFFF5F5FA),
          borderRadius: BorderRadius.circular(12),
          border: uploaded ? Border.all(color: const Color(0xFF3DAA6E), width: 1) : null,
        ),
        child: Row(
          children: [
            Icon(
              uploaded ? Icons.check_circle_rounded : icon,
              size: 20,
              color: uploaded ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: uploaded ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E)),
              ),
            ),
            Icon(
              uploaded ? Icons.edit_rounded : Icons.add_rounded,
              size: 16,
              color: uploaded ? const Color(0xFF3DAA6E) : const Color(0xFF9E9E9E),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A)),
    );
  }
}

class _DashField extends StatelessWidget {
  const _DashField({
    required this.controller,
    required this.hint,
    required this.icon,
    this.keyboardType,
  });
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 15, color: Color(0xFF1A1A1A)),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFBDBDBD)),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF9E9E9E)),
        filled: true,
        fillColor: const Color(0xFFF5F5FA),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFE26E80), width: 1.5)),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      ),
    );
  }
}
