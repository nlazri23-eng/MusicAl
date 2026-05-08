import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/routes.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/auth_modal.dart';

// ---------------------------------------------------------------------------
// Data model
// ---------------------------------------------------------------------------

class _VenueData {
  const _VenueData({
    required this.name,
    required this.type,
    required this.rating,
    required this.distance,
    required this.tags,
    required this.roomCode,
    required this.nowPlayingTitle,
    required this.nowPlayingArtist,
    this.isCurrent = false,
  });

  final String name;
  final String type; // 'cafe' | 'gym' | 'travel' | 'event'
  final double rating;
  final String distance;
  final List<String> tags;
  final String roomCode;
  final String nowPlayingTitle;
  final String nowPlayingArtist;
  final bool isCurrent;
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class BrowseVenuesScreen extends StatefulWidget {
  const BrowseVenuesScreen({super.key});

  @override
  State<BrowseVenuesScreen> createState() => _BrowseVenuesScreenState();
}

class _BrowseVenuesScreenState extends State<BrowseVenuesScreen> {
  String _selectedFilter = 'All';
  final _searchController = TextEditingController();

  static const _filters = ['All', 'Café', 'Gym', 'Travel', 'Event'];

  static const _venues = [
    _VenueData(
      name: 'The Cozy Bean',
      type: 'cafe',
      rating: 4.8,
      distance: '0.3 km',
      tags: ['Cozy', 'Wi-Fi', 'Specialty coffee'],
      roomCode: 'BEAN42',
      nowPlayingTitle: 'Blinding Lights',
      nowPlayingArtist: 'The Weeknd',
      isCurrent: true,
    ),
    _VenueData(
      name: 'Iron Pulse Gym',
      type: 'gym',
      rating: 4.6,
      distance: '0.8 km',
      tags: ['High-energy', 'Modern equipment'],
      roomCode: 'IRON77',
      nowPlayingTitle: 'Stronger',
      nowPlayingArtist: 'YE',
    ),
    _VenueData(
      name: 'City Express Bus',
      type: 'travel',
      rating: 4.3,
      distance: '0.1 km',
      tags: ['Express route', 'Comfortable ride'],
      roomCode: 'BUS101',
      nowPlayingTitle: 'Emmenez-moi',
      nowPlayingArtist: 'Charles Aznavour',
    ),
    _VenueData(
      name: "Sam's Birthday Bash",
      type: 'event',
      rating: 4.9,
      distance: '1.2 km',
      tags: ['Private party', 'Live vibes'],
      roomCode: 'SAM25',
      nowPlayingTitle: 'SEE YOU AGAIN',
      nowPlayingArtist: 'Tyler, The Creator',
    ),
    _VenueData(
      name: 'The Daily Grind',
      type: 'cafe',
      rating: 4.5,
      distance: '1.1 km',
      tags: ['Espresso bar', 'Study-friendly'],
      roomCode: 'GRIND1',
      nowPlayingTitle: 'Levitating',
      nowPlayingArtist: 'Dua Lipa',
    ),
    _VenueData(
      name: 'IronHouse Gym',
      type: 'gym',
      rating: 4.4,
      distance: '1.5 km',
      tags: ['Weights', 'CrossFit'],
      roomCode: 'IRON88',
      nowPlayingTitle: 'POWER',
      nowPlayingArtist: 'Kanye West',
    ),
    _VenueData(
      name: 'Dublin Bay Cruises',
      type: 'travel',
      rating: 4.7,
      distance: '2.0 km',
      tags: ['Scenic views', 'All-weather'],
      roomCode: 'BAY007',
      nowPlayingTitle: 'Wonderwall',
      nowPlayingArtist: 'Oasis',
    ),
    _VenueData(
      name: 'Hangar 6',
      type: 'event',
      rating: 4.8,
      distance: '1.8 km',
      tags: ['Dance floor', 'Late night'],
      roomCode: 'HNG6DJ',
      nowPlayingTitle: 'Feels Like Summer',
      nowPlayingArtist: 'Childish Gambino',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openVenue(_VenueData venue) {
    if (!venue.isCurrent) {
      Navigator.pushNamed(context, AppRoutes.joinRoom);
      return;
    }
    if (venue.type == 'event') {
      Navigator.pushNamed(
        context,
        AppRoutes.eventRoom,
        arguments: {'roomCode': venue.roomCode, 'eventTitle': venue.name},
      );
    } else {
      Navigator.pushNamed(
        context,
        AppRoutes.guestRoom,
        arguments: {
          'roomCode': venue.roomCode,
          'venueName': venue.name,
          'mode': venue.type,
        },
      );
    }
  }

  List<_VenueData> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _venues.where((v) {
      final matchesFilter = _selectedFilter == 'All' ||
          v.type == _selectedFilter.toLowerCase();
      final matchesSearch = query.isEmpty ||
          v.name.toLowerCase().contains(query) ||
          v.tags.any((t) => t.toLowerCase().contains(query));
      return matchesFilter && matchesSearch;
    }).toList();
  }

  _VenueData? get _currentVenue =>
      _venues.where((v) => v.isCurrent).firstOrNull;

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final current = _currentVenue;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    _buildSearchBar(),
                    const SizedBox(height: 14),
                    _buildFilterChips(),
                    if (current != null && _selectedFilter == 'All' &&
                        _searchController.text.isEmpty) ...[
                      const SizedBox(height: 24),
                      _buildSectionLabel('Your current venue'),
                      const SizedBox(height: 10),
                      _CurrentVenueCard(venue: current, onTap: () => _openVenue(current)),
                    ],
                    const SizedBox(height: 24),
                    _buildSectionLabel('All venues near you'),
                    const SizedBox(height: 10),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(top: 32),
                        child: Center(
                          child: Text(
                            'No venues found',
                            style: TextStyle(fontSize: 15, color: Color(0xFF9E9E9E)),
                          ),
                        ),
                      )
                    else
                      ...filtered.map((v) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: _VenueCard(venue: v, onTap: () => _openVenue(v)),
                          )),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---- Top bar -------------------------------------------------------------

  Widget _buildTopBar(BuildContext context) {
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
              child: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF1A1A1A)),
            ),
          ),
          const Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _AppLogo(),
                SizedBox(width: 8),
                Text(
                  'musiCAL',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => showAuthModal(context),
            child: Consumer<AuthProvider>(
              builder: (_, auth, __) => Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: auth.isAuthenticated ? const Color(0xFFE26E80) : Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Icon(
                  auth.isAuthenticated ? Icons.person : Icons.person_outline,
                  size: 20,
                  color: auth.isAuthenticated ? Colors.white : const Color(0xFF1A1A1A),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- Search bar ----------------------------------------------------------

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Search for venues',
          hintStyle: TextStyle(fontSize: 15, color: Color(0xFFAAAAAA)),
          prefixIcon: Icon(Icons.search, color: Color(0xFFAAAAAA), size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // ---- Filter chips --------------------------------------------------------

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _filters.map((f) {
          final selected = _selectedFilter == f;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedFilter = f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF1A1A1A) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: selected ? const Color(0xFF1A1A1A) : const Color(0xFFE0E0E0),
                  ),
                ),
                child: Text(
                  f,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: selected ? Colors.white : const Color(0xFF1A1A1A),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  // ---- Section label -------------------------------------------------------

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: Color(0xFF9E9E9E),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// App logo (small, reused in top bar)
// ---------------------------------------------------------------------------

class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(9),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Current venue card
// ---------------------------------------------------------------------------

class _CurrentVenueCard extends StatelessWidget {
  const _CurrentVenueCard({required this.venue, required this.onTap});
  final _VenueData venue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _typeStyle(venue.type);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: style.badgeBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(style.icon, color: style.badgeFg, size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    venue.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${style.label} · You\'re here now',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
                  ),
                  const SizedBox(height: 6),
                  _NowPlayingRow(title: venue.nowPlayingTitle, artist: venue.nowPlayingArtist),
                ],
              ),
            ),
            const _LiveBadge(),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Venue card
// ---------------------------------------------------------------------------

class _VenueCard extends StatelessWidget {
  const _VenueCard({required this.venue, required this.onTap});
  final _VenueData venue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final style = _typeStyle(venue.type);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Badge row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _TypeBadge(style: style),
                const _LiveBadge(),
              ],
            ),
            const SizedBox(height: 12),
            // Venue name
            Text(
              venue.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
            const SizedBox(height: 8),
            // Rating + distance
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 16, color: Color(0xFFFFB300)),
                const SizedBox(width: 4),
                Text(
                  venue.rating.toString(),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
                const SizedBox(width: 12),
                Container(width: 1, height: 14, color: const Color(0xFFE0E0E0)),
                const SizedBox(width: 12),
                const Icon(Icons.location_on_outlined, size: 14, color: Color(0xFF9E9E9E)),
                const SizedBox(width: 3),
                Text(
                  venue.distance,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            _NowPlayingRow(title: venue.nowPlayingTitle, artist: venue.nowPlayingArtist),
            const SizedBox(height: 10),
            // Tags
            Wrap(
              spacing: 6,
              children: venue.tags
                  .map((t) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8F8F8),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          t,
                          style: const TextStyle(fontSize: 12, color: Color(0xFF6E6E73)),
                        ),
                      ))
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Now playing row
// ---------------------------------------------------------------------------

class _NowPlayingRow extends StatelessWidget {
  const _NowPlayingRow({required this.title, required this.artist});
  final String title;
  final String artist;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.music_note_rounded, size: 13, color: Color(0xFFE26E80)),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            '$title · $artist',
            style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Type badge
// ---------------------------------------------------------------------------

class _TypeBadge extends StatelessWidget {
  const _TypeBadge({required this.style});
  final _TypeStyle style;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: style.badgeBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(style.icon, size: 13, color: style.badgeFg),
          const SizedBox(width: 5),
          Text(
            style.label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: style.badgeFg,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Live badge
// ---------------------------------------------------------------------------

class _LiveBadge extends StatelessWidget {
  const _LiveBadge();

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.wifi, size: 14, color: Color(0xFF34C759)),
        SizedBox(width: 4),
        Text(
          'Live',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF34C759),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Type style helper
// ---------------------------------------------------------------------------

class _TypeStyle {
  const _TypeStyle({
    required this.label,
    required this.icon,
    required this.badgeBg,
    required this.badgeFg,
  });

  final String label;
  final IconData icon;
  final Color badgeBg;
  final Color badgeFg;
}

_TypeStyle _typeStyle(String type) {
  switch (type) {
    case 'gym':
      return const _TypeStyle(
        label: 'Gym',
        icon: Icons.fitness_center,
        badgeBg: Color(0xFFE8F5E9),
        badgeFg: Color(0xFF2E7D32),
      );
    case 'travel':
      return const _TypeStyle(
        label: 'Travel',
        icon: Icons.directions_bus,
        badgeBg: Color(0xFFE3F2FD),
        badgeFg: Color(0xFF1565C0),
      );
    case 'event':
      return const _TypeStyle(
        label: 'Event',
        icon: Icons.celebration,
        badgeBg: Color(0xFFFCE4EC),
        badgeFg: Color(0xFFC2185B),
      );
    default: // cafe
      return const _TypeStyle(
        label: 'Café',
        icon: Icons.local_cafe,
        badgeBg: Color(0xFFFFF8E1),
        badgeFg: Color(0xFFF57F17),
      );
  }
}
