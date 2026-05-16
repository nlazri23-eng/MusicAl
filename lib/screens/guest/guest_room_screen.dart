import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/music_queue.dart';
import '../../models/spotify_playback_state.dart';
import '../../providers/auth_provider.dart';
import '../../services/music_service.dart';
import '../../services/spotify_auth_service.dart';
import '../../services/spotify_playback_service.dart';
import '../../widgets/gradient_button.dart';
import '../../widgets/song_suggestion_sheet.dart';

// ---------------------------------------------------------------------------
// Local data models
// ---------------------------------------------------------------------------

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

// ---------------------------------------------------------------------------
// Main screen
// ---------------------------------------------------------------------------

class GuestRoomScreen extends StatefulWidget {
  const GuestRoomScreen({super.key});

  @override
  State<GuestRoomScreen> createState() => _GuestRoomScreenState();
}

class _GuestRoomScreenState extends State<GuestRoomScreen> {
  int _selectedTab = 0; // 0 = Queue, 1 = Promos, 2 = Connect
  late final String _guestVoterId =
      'guest_${DateTime.now().microsecondsSinceEpoch}';

  static const List<_PromoData> _promos = [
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

  // Voting: single-vote system — moving a vote un-votes the old selection.
  void _showReviewSheet() {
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

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomId = args?['roomId'] as String?;
    final roomCode = (args?['roomCode'] as String? ?? 'BEAN42').toUpperCase();
    final roomName = args?['roomName'] as String? ?? 'Room';

    if (roomId == null || roomId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Room not found.')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F2F7),
      body: SafeArea(
        child: Column(
          children: [
            _Header(roomCode: roomCode, roomName: roomName),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    const _NowPlayingCard(),
                    const SizedBox(height: 16),
                    _buildTabBar(),
                    const SizedBox(height: 16),
                    if (_selectedTab == 0) _buildQueueTab(roomId),
                    if (_selectedTab == 1) _buildPromosTab(),
                    if (_selectedTab == 2) _buildConnectTab(),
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

  // ---- Tab bar -----------------------------------------------------------

  Widget _buildTabBar() {
    const tabs = ['Queue', 'Promos', 'Connect'];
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
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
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

  // ---- Queue tab ---------------------------------------------------------

  Widget _buildQueueTab(String roomId) {
    final musicService = context.read<MusicService>();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GradientButton(
          label: 'Suggest a Song',
          onPressed: () => _showSuggestSongSheet(roomId),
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
        StreamBuilder<List<QueueEntry>>(
          stream: musicService.watchQueue(roomId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  snapshot.error.toString(),
                  style: const TextStyle(color: Colors.red),
                ),
              );
            }

            final queue = (snapshot.data ?? [])
                .where(
                  (entry) =>
                      entry.status != QueueEntryStatus.rejected &&
                      entry.status != QueueEntryStatus.played,
                )
                .toList();
            if (queue.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(top: 24),
                child: Center(child: Text('No songs suggested yet.')),
              );
            }

            return Column(
              children: List.generate(queue.length, (i) {
                final entry = queue[i];
                final voterId = _currentVoterId();
                final voted = entry.voterIds.contains(voterId);
                return _SongRow(
                  rank: i + 1,
                  entry: entry,
                  voted: voted,
                  onVote:
                      voted ? null : () => _vote(roomId, entry.entryId, voterId),
                );
              }),
            );
          },
        ),
      ],
    );
  }

  String _currentVoterId() {
    final user = context.read<AuthProvider>().currentUser;
    return user?.userId ?? _guestVoterId;
  }

  Future<void> _vote(String roomId, String entryId, String voterId) async {
    try {
      final didVote = await context.read<MusicService>().vote(
            roomId: roomId,
            entryId: entryId,
            voterId: voterId,
          );
      if (!didVote && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('You already voted for this song.')),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _showSuggestSongSheet(String roomId) async {
    final song = await showSongSuggestionSheet(
      context,
      spotifyRole: SpotifyUserRole.guest,
    );

    if (!mounted || song == null) return;

    final user = context.read<AuthProvider>().currentUser;

    try {
      await context.read<MusicService>().suggestSong(
            roomId: roomId,
            song: song,
            suggestedBy: user?.userId ?? 'guest',
            allowExplicit: true,
          );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    }
  }

  // ---- Promos tab --------------------------------------------------------

  Widget _buildPromosTab() {
    return Column(
      children: _promos.map((p) => _PromoItem(promo: p)).toList(),
    );
  }

  // ---- Connect tab -------------------------------------------------------

  Widget _buildConnectTab() {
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
        // View Menu — tinted, non-interactive
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3E0),
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.restaurant_menu, color: Color(0xFFD2A756), size: 20),
              SizedBox(width: 10),
              Text(
                'View Menu',
                style: TextStyle(
                  color: Color(0xFFD2A756),
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GradientButton(
          label: 'Leave a Review',
          onPressed: _showReviewSheet,
          icon: const Icon(Icons.star_border, color: Colors.white, size: 18),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Now Playing card — polls Spotify every 5 s
// ---------------------------------------------------------------------------

class _NowPlayingCard extends StatefulWidget {
  const _NowPlayingCard();

  @override
  State<_NowPlayingCard> createState() => _NowPlayingCardState();
}

class _NowPlayingCardState extends State<_NowPlayingCard> {
  SpotifyPlaybackState? _state;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _poll());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _poll() async {
    final auth = context.read<SpotifyAuthService>();
    final isAuthed = await auth.isAuthenticated(SpotifyUserRole.host);
    if (!isAuthed || !mounted) return;

    try {
      final state = await context.read<SpotifyPlaybackService>().getCurrentPlayback();
      if (mounted) setState(() => _state = state);
    } catch (_) {
      // Silent — show placeholder if polling fails
    }
  }

  String _formatMs(int ms) {
    final total = Duration(milliseconds: ms);
    final m = total.inMinutes.remainder(60).toString().padLeft(1, '0');
    final s = total.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final track = _state?.currentTrack;
    final duration = track?.durationMs ?? 0;
    final progress = _state?.progressMs ?? 0;
    final progressValue = (duration > 0) ? (progress / duration).clamp(0.0, 1.0) : 0.0;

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
              // Album art
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: track?.album.thumbnailUrl != null
                    ? Image.network(
                        track!.album.thumbnailUrl!,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _artPlaceholder(),
                      )
                    : _artPlaceholder(),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _state?.isPlaying == true ? 'Now Playing' : 'Paused',
                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      track?.name ?? '—',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      track?.artistNames ?? 'No track playing',
                      style: const TextStyle(fontSize: 14, color: Colors.white70),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progressValue.toDouble(),
              backgroundColor: Colors.white30,
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _formatMs(progress),
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
              Text(
                _formatMs(duration),
                style: const TextStyle(fontSize: 11, color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _artPlaceholder() => Container(
        width: 72,
        height: 72,
        decoration: BoxDecoration(
          color: const Color(0xFF5A3A1A),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.music_note, color: Colors.white54, size: 36),
      );
}

// ---------------------------------------------------------------------------
// Header widget
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.roomCode, required this.roomName});
  final String roomCode;
  final String roomName;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Back button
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
              // App brand + venue name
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
                            'musicalAL',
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
                      roomName,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ],
                ),
              ),
              // Attendee count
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
          // Room code pill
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
    required this.entry,
    required this.voted,
    required this.onVote,
  });

  final int rank;
  final QueueEntry entry;
  final bool voted;
  final VoidCallback? onVote;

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
                color: const Color(0xFFE26E80),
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
                    entry.song.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    entry.song.artist,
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
                    '${entry.voteCount}',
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
  const _PromoItem({required this.promo});
  final _PromoData promo;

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
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(promo.icon, color: const Color(0xFFD2A756), size: 24),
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
            // Title + close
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
            // Star rating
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
            // Text field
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
