import 'package:flutter/material.dart';

// ── Points data ───────────────────────────────────────────────────────────────

class _Entry {
  final String task;
  final String venueName;
  final String date;
  final int points;

  const _Entry({
    required this.task,
    required this.venueName,
    required this.date,
    required this.points,
  });
}

const _mockHistory = [
  _Entry(task: 'Left a review',          venueName: 'Iron Pulse Gym', date: '14.03.2026', points: 10),
  _Entry(task: 'Visited on a weekday',   venueName: 'Sky Lounge',     date: '12.03.2026', points: 5),
  _Entry(task: 'Referred a friend',      venueName: 'The Loft Bar',   date: '08.03.2026', points: 25),
  _Entry(task: 'Completed check-in',     venueName: 'Café Besa',      date: '05.03.2026', points: 5),
  _Entry(task: 'Won song vote',          venueName: 'The Loft Bar',   date: '01.03.2026', points: 15),
  _Entry(task: 'Left a review',          venueName: 'Sky Lounge',     date: '25.02.2026', points: 10),
  _Entry(task: 'Weekend warrior streak', venueName: 'Iron Pulse Gym', date: '20.02.2026', points: 20),
  _Entry(task: 'Completed check-in',     venueName: 'Sky Lounge',     date: '15.02.2026', points: 5),
  _Entry(task: 'Referred a friend',      venueName: 'Café Besa',      date: '10.02.2026', points: 25),
  _Entry(task: 'Left a review',          venueName: 'The Loft Bar',   date: '05.02.2026', points: 10),
];

// ── Coupon data ───────────────────────────────────────────────────────────────

class _CouponEntry {
  final String couponName;
  final String date;
  final int pointsCost;

  const _CouponEntry({
    required this.couponName,
    required this.date,
    required this.pointsCost,
  });
}

final _mockCoupons = <String, List<_CouponEntry>>{
  'Iron Pulse Gym': [
    const _CouponEntry(couponName: 'Free Protein Bar', date: '28.04.2026', pointsCost: 50),
    const _CouponEntry(couponName: 'Guest Pass',        date: '10.03.2026', pointsCost: 100),
  ],
  'Sky Lounge': [
    const _CouponEntry(couponName: 'Happy Hour Drink', date: '15.04.2026', pointsCost: 30),
    const _CouponEntry(couponName: 'Cocktail Upgrade', date: '20.02.2026', pointsCost: 45),
  ],
  'The Loft Bar': [
    const _CouponEntry(couponName: 'VIP Table Booking', date: '02.04.2026', pointsCost: 80),
  ],
  'Café Besa': [
    const _CouponEntry(couponName: 'Free Coffee', date: '25.03.2026', pointsCost: 40),
  ],
};

final _couponFlatList = () {
  final items = <Object>[];
  for (final e in _mockCoupons.entries) {
    items.add(e.key);
    items.addAll(e.value);
  }
  return items;
}();

// ── Screen ────────────────────────────────────────────────────────────────────

class PointsHistoryScreen extends StatelessWidget {
  const PointsHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final total = _mockHistory.fold(0, (sum, e) => sum + e.points);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F2F7),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                child: Row(
                  children: [
                    _CircleButton(
                      icon: Icons.arrow_back_ios_new_rounded,
                      onTap: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Center(
                        child: Text(
                          'MusicAL',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1A1A1A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  'Activity',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE0E0E0)),
                  ),
                  child: TabBar(
                    indicator: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE26E80), Color(0xFFD2A756)],
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelColor: Colors.white,
                    unselectedLabelColor: const Color(0xFF9E9E9E),
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    padding: const EdgeInsets.all(3),
                    tabs: const [
                      Tab(text: 'Points'),
                      Tab(text: 'Coupons'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  children: [
                    ListView.separated(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                      itemCount: _mockHistory.length + 1,
                      separatorBuilder: (_, i) => i == 0
                          ? const SizedBox(height: 12)
                          : const Divider(height: 1, color: Color(0xFFF0F0F0)),
                      itemBuilder: (_, i) {
                        if (i == 0) return _SummaryCard(total: total);
                        return _EntryRow(entry: _mockHistory[i - 1]);
                      },
                    ),
                    ListView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
                      itemCount: _couponFlatList.length,
                      itemBuilder: (_, i) {
                        final item = _couponFlatList[i];
                        if (item is String) {
                          return _VenueHeader(venueName: item);
                        }
                        return _CouponRow(coupon: item as _CouponEntry);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Summary card ──────────────────────────────────────────────────────────────

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2CB67D), Color(0xFF1E9463)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          const Icon(Icons.star_rounded, color: Colors.white, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total points earned',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 2),
              Text(
                '$total pts',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Text(
            '${_mockHistory.length} tasks',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

// ── Points entry row ──────────────────────────────────────────────────────────

class _EntryRow extends StatelessWidget {
  const _EntryRow({required this.entry});

  final _Entry entry;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.task,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${entry.venueName}  ·  ${entry.date}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '+${entry.points}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2CB67D),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Coupon venue section header ───────────────────────────────────────────────

class _VenueHeader extends StatelessWidget {
  const _VenueHeader({required this.venueName});

  final String venueName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 6),
      child: Text(
        venueName.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Color(0xFF9E9E9E),
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ── Coupon entry row ──────────────────────────────────────────────────────────

class _CouponRow extends StatelessWidget {
  const _CouponRow({required this.coupon});

  final _CouponEntry coupon;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.couponName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  coupon.date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF9E9E9E),
                  ),
                ),
              ],
            ),
          ),
          Text(
            '-${coupon.pointsCost}',
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFFE26E80),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Circle button ─────────────────────────────────────────────────────────────

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF1A1A1A)),
      ),
    );
  }
}
