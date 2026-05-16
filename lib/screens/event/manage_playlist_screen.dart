import 'package:flutter/material.dart';
import '../../widgets/gradient_button.dart';

// ---------------------------------------------------------------------------
// Constants & models
// ---------------------------------------------------------------------------

const _allGenres = [
  'Pop', 'Rock', 'Hip-Hop', 'EDM', 'R&B', 'Country',
  'Jazz', 'Classical', 'Latin', 'Metal', 'Reggaeton',
  'Indie', 'Soul', 'Funk', 'House',
];

const _allVibes = [
  'Chill', 'Energetic', 'Happy', 'Romantic', 'Party',
  'Relaxed', 'Upbeat', 'Mellow', 'Hype', 'Focus', 'Feel-Good', 'Late Night',
];

class _PendingSong {
  _PendingSong({
    required this.title,
    required this.artist,
    required this.suggestedBy,
    required this.albumColor,
  });
  final String title;
  final String artist;
  final String suggestedBy;
  final Color albumColor;
}

class _QueueEntry {
  _QueueEntry({
    required this.title,
    required this.artist,
    required this.votes,
    required this.albumColor,
  });
  final String title;
  final String artist;
  final int votes;
  final Color albumColor;
}

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class ManagePlaylistScreen extends StatefulWidget {
  const ManagePlaylistScreen({super.key});

  @override
  State<ManagePlaylistScreen> createState() => _ManagePlaylistScreenState();
}

class _ManagePlaylistScreenState extends State<ManagePlaylistScreen> {
  // Vibe
  final Set<String> _selectedVibes = {'Chill'};
  String? _customVibe;

  // Settings
  bool _requireApproval = true;

  // Genre blacklist
  final Set<String> _blockedGenres = {};

  // Pending approval
  final List<_PendingSong> _pending = [
    _PendingSong(title: 'Anti-Hero', artist: 'Taylor Swift', suggestedBy: 'Alex M.', albumColor: const Color(0xFF1565C0)),
    _PendingSong(title: 'Unholy', artist: 'Sam Smith & Kim Petras', suggestedBy: 'Jordan K.', albumColor: const Color(0xFF37474F)),
    _PendingSong(title: 'Hold My Hand', artist: 'Lady Gaga', suggestedBy: 'Sam T.', albumColor: const Color(0xFFAD1457)),
    _PendingSong(title: 'Calm Down', artist: 'Rema & Selena Gomez', suggestedBy: 'Riley P.', albumColor: const Color(0xFF00897B)),
  ];

  // Current queue
  final List<_QueueEntry> _queue = [
    _QueueEntry(title: 'Blinding Lights', artist: 'The Weeknd', votes: 24, albumColor: const Color(0xFF37203A)),
    _QueueEntry(title: 'Levitating', artist: 'Dua Lipa', votes: 18, albumColor: const Color(0xFF7B1FA2)),
    _QueueEntry(title: 'Heat Waves', artist: 'Glass Animals', votes: 14, albumColor: const Color(0xFFE65100)),
    _QueueEntry(title: 'As It Was', artist: 'Harry Styles', votes: 11, albumColor: const Color(0xFF00897B)),
    _QueueEntry(title: 'Anti-Hero', artist: 'Taylor Swift', votes: 9, albumColor: const Color(0xFF1565C0)),
  ];

  // ---- Actions -------------------------------------------------------------

  void _toggleGenre(String genre) {
    setState(() {
      if (_blockedGenres.contains(genre)) {
        _blockedGenres.remove(genre);
      } else {
        _blockedGenres.add(genre);
      }
    });
  }

  void _approveSong(int index) {
    final song = _pending[index];
    setState(() {
      _pending.removeAt(index);
      _queue.add(_QueueEntry(
        title: song.title,
        artist: song.artist,
        votes: 0,
        albumColor: song.albumColor,
      ));
    });
  }

  void _rejectSong(int index) {
    setState(() => _pending.removeAt(index));
  }

  void _approveAll() {
    setState(() {
      for (final song in _pending) {
        _queue.add(_QueueEntry(
          title: song.title,
          artist: song.artist,
          votes: 0,
          albumColor: song.albumColor,
        ));
      }
      _pending.clear();
    });
  }

  void _removeFromQueue(int index) {
    setState(() => _queue.removeAt(index));
  }

  void _saveChanges() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Playlist settings saved'),
        backgroundColor: const Color(0xFFE26E80),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
    Navigator.pop(context);
  }

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      bottomNavigationBar: Container(
        color: const Color(0xFFF8F8F8),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: GradientButton(
              label: 'Save Changes',
              onPressed: _saveChanges,
              icon: const Icon(Icons.save_alt_rounded, color: Colors.white, size: 18),
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  children: [
                    _buildMusicVibe(),
                    const SizedBox(height: 14),
                    _buildSettingsCard(),
                    const SizedBox(height: 14),
                    _buildGenreBlacklist(),
                    const SizedBox(height: 14),
                    if (_requireApproval) ...[
                      _buildPendingApproval(),
                      const SizedBox(height: 14),
                    ],
                    _buildCurrentQueue(),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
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
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Manage Playlist',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                ),
                Text('Host controls', style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMusicVibe() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardSectionHeader(icon: Icons.music_note_rounded, label: 'Music Vibe'),
          const SizedBox(height: 4),
          const Text(
            'Set the atmosphere for your room',
            style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              ..._allVibes.map((vibe) {
                final selected = _selectedVibes.contains(vibe);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _selectedVibes.remove(vibe);
                    } else {
                      _selectedVibes.add(vibe);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: selected ? const Color(0xFFFCE4EC) : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: selected ? const Color(0xFFE26E80) : Colors.transparent,
                      ),
                    ),
                    child: Text(
                      vibe,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                        color: selected ? const Color(0xFFE26E80) : const Color(0xFF5E5E5E),
                      ),
                    ),
                  ),
                );
              }),
              if (_customVibe != null)
                GestureDetector(
                  onTap: () => setState(() {
                    if (_selectedVibes.contains(_customVibe)) {
                      _selectedVibes.remove(_customVibe);
                    } else {
                      _selectedVibes.add(_customVibe!);
                    }
                  }),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                    decoration: BoxDecoration(
                      color: _selectedVibes.contains(_customVibe) ? const Color(0xFFFCE4EC) : const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _selectedVibes.contains(_customVibe) ? const Color(0xFFE26E80) : Colors.transparent,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _customVibe!,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: _selectedVibes.contains(_customVibe) ? FontWeight.w600 : FontWeight.normal,
                            color: _selectedVibes.contains(_customVibe) ? const Color(0xFFE26E80) : const Color(0xFF5E5E5E),
                          ),
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => setState(() {
                            _selectedVibes.remove(_customVibe);
                            _customVibe = null;
                          }),
                          child: const Icon(Icons.close_rounded, size: 14, color: Color(0xFF9E9E9E)),
                        ),
                      ],
                    ),
                  ),
                ),
              GestureDetector(
                onTap: () async {
                  final ctrl = TextEditingController();
                  final result = await showDialog<String>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      title: const Text('Custom vibe', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      content: TextField(
                        controller: ctrl,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          hintText: 'e.g. Sunday Morning',
                          filled: true,
                          fillColor: const Color(0xFFF5F5F5),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (v) => Navigator.pop(ctx, v.trim()),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
                        TextButton(
                          onPressed: () => Navigator.pop(ctx, ctrl.text.trim()),
                          child: const Text('Add', style: TextStyle(color: Color(0xFFE26E80), fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  );
                  if (result != null && result.isNotEmpty) {
                    setState(() {
                      if (_customVibe != null) _selectedVibes.remove(_customVibe);
                      _customVibe = result;
                      _selectedVibes.add(result);
                    });
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.transparent),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 15, color: Color(0xFF9E9E9E)),
                      SizedBox(width: 4),
                      Text('Custom', style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsCard() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardSectionHeader(icon: Icons.tune_rounded, label: 'Queue Settings'),
          const SizedBox(height: 16),
          _SettingsRow(
            icon: Icons.how_to_reg_rounded,
            iconColor: const Color(0xFF9C27B0),
            title: 'Require song approval',
            subtitle: 'Review suggestions before they join the queue',
            value: _requireApproval,
            onChanged: (v) => setState(() => _requireApproval = v),
          ),
        ],
      ),
    );
  }

  Widget _buildGenreBlacklist() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _CardSectionHeader(icon: Icons.block_rounded, label: 'Genre Blacklist'),
              const Spacer(),
              if (_blockedGenres.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _blockedGenres.clear()),
                  child: const Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFFE26E80),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Tap a genre to block it from the queue',
            style: TextStyle(fontSize: 13, color: Color(0xFF9E9E9E)),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allGenres.map((genre) {
              final isBlocked = _blockedGenres.contains(genre);
              return GestureDetector(
                onTap: () => _toggleGenre(genre),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: isBlocked ? const Color(0xFFFCE4EC) : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isBlocked ? const Color(0xFFE26E80) : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isBlocked) ...[
                        const Icon(Icons.block_rounded, size: 13, color: Color(0xFFE26E80)),
                        const SizedBox(width: 4),
                      ],
                      Text(
                        genre,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isBlocked ? FontWeight.w600 : FontWeight.normal,
                          color: isBlocked ? const Color(0xFFE26E80) : const Color(0xFF5E5E5E),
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
    );
  }

  Widget _buildPendingApproval() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _CardSectionHeader(icon: Icons.pending_actions_rounded, label: 'Pending Approval'),
              const SizedBox(width: 8),
              if (_pending.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9800),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${_pending.length}',
                    style: const TextStyle(
                      color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              const Spacer(),
              if (_pending.length > 1)
                GestureDetector(
                  onTap: _approveAll,
                  child: const Text(
                    'Approve all',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF4CAF50),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_pending.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('No pending songs', style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E))),
              ),
            )
          else
            ...List.generate(_pending.length, (i) {
              final song = _pending[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: song.albumColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.music_note_rounded, color: song.albumColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A),
                            ),
                          ),
                          Text(
                            '${song.artist} · by ${song.suggestedBy}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _rejectSong(i),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEBEE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.close_rounded, color: Color(0xFFE26E80), size: 18),
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _approveSong(i),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.check_rounded, color: Color(0xFF4CAF50), size: 18),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildCurrentQueue() {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardSectionHeader(icon: Icons.queue_music_rounded, label: 'Current Queue'),
          const SizedBox(height: 16),
          if (_queue.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Text('Queue is empty', style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E))),
              ),
            )
          else
            ...List.generate(_queue.length, (i) {
              final song = _queue[i];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 20,
                      child: Text(
                        '${i + 1}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF9E9E9E),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: song.albumColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.music_note_rounded, color: Colors.white60, size: 22),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            song.title,
                            style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A),
                            ),
                          ),
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  song.artist,
                                  style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.favorite, size: 12, color: Color(0xFFE26E80)),
                              const SizedBox(width: 2),
                              Text(
                                '${song.votes}',
                                style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _removeFromQueue(i),
                      child: Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5F5F5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.delete_outline_rounded,
                          color: Color(0xFFBDBDBD),
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared widgets
// ---------------------------------------------------------------------------

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }
}

class _CardSectionHeader extends StatelessWidget {
  const _CardSectionHeader({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 13, color: Colors.white),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A),
          ),
        ),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: iconColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A),
                ),
              ),
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
            ],
          ),
        ),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: const Color(0xFFE26E80),
          activeTrackColor: const Color(0xFFFCE4EC),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
      ],
    );
  }
}
