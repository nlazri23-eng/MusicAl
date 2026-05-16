import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/auth_modal.dart';
import '../../widgets/gradient_button.dart';
import 'manage_playlist_screen.dart';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class _SongData {
  _SongData({required this.title, required this.artist, required this.votes, required this.albumColor});
  final String title;
  final String artist;
  int votes;
  final Color albumColor;
}

class _AnnouncementData {
  const _AnnouncementData({required this.message, required this.timeAgo, required this.emoji});
  final String message;
  final String timeAgo;
  final String emoji;
}

const _announcementEmojis = [
  '📢', '🎉', '🎂', '🍕', '📸', '🎵', '🎤', '🙌',
  '💃', '🍻', '🎁', '🏆', '❤️', '✨', '🔥', '⚠️',
];

class _PollData {
  const _PollData({required this.question, required this.options, this.emoji = ''});
  final String question;
  final List<String> options;
  final String emoji;
}

class _ScheduleItem {
  const _ScheduleItem({required this.time, required this.title, this.description = ''});
  final String time;
  final String title;
  final String description;
}

class _MockSong {
  const _MockSong({required this.title, required this.artist, required this.albumColor});
  final String title;
  final String artist;
  final Color albumColor;
}

const _mockSongs = [
  _MockSong(title: 'As It Was', artist: 'Harry Styles', albumColor: Color(0xFF00897B)),
  _MockSong(title: 'Anti-Hero', artist: 'Taylor Swift', albumColor: Color(0xFF1565C0)),
  _MockSong(title: 'Flowers', artist: 'Miley Cyrus', albumColor: Color(0xFFAD1457)),
  _MockSong(title: 'Unholy', artist: 'Sam Smith & Kim Petras', albumColor: Color(0xFF37474F)),
  _MockSong(title: 'Shivers', artist: 'Ed Sheeran', albumColor: Color(0xFFE65100)),
  _MockSong(title: 'Easy On Me', artist: 'Adele', albumColor: Color(0xFF4E342E)),
  _MockSong(title: 'Running Up That Hill', artist: 'Kate Bush', albumColor: Color(0xFF4A148C)),
  _MockSong(title: 'Golden Hour', artist: 'JVKE', albumColor: Color(0xFFF57F17)),
];

// ---------------------------------------------------------------------------
// Screen
// ---------------------------------------------------------------------------

class EventRoomScreen extends StatefulWidget {
  const EventRoomScreen({super.key});

  @override
  State<EventRoomScreen> createState() => _EventRoomScreenState();
}

class _EventRoomScreenState extends State<EventRoomScreen> {
  int _selectedTab = 0;
  bool _isPaused = false;

  // Queue
  int _votedSongIndex = -1;
  final List<_SongData> _queue = [
    _SongData(title: 'Levitating', artist: 'Dua Lipa', votes: 18, albumColor: const Color(0xFF7B1FA2)),
    _SongData(title: 'Stay', artist: 'The Kid LAROI & Justin Bieber', votes: 15, albumColor: const Color(0xFF1565C0)),
    _SongData(title: 'Heat Waves', artist: 'Glass Animals', votes: 12, albumColor: const Color(0xFFE65100)),
    _SongData(title: 'Peaches', artist: 'Justin Bieber', votes: 9, albumColor: const Color(0xFF2E7D32)),
    _SongData(title: 'Good 4 U', artist: 'Olivia Rodrigo', votes: 7, albumColor: const Color(0xFF6A1B9A)),
  ];

  // Hub – announcements
  final List<_AnnouncementData> _announcements = [
    const _AnnouncementData(message: 'Last call for song requests — submit yours now!', timeAgo: '2 min ago', emoji: '🎵'),
    const _AnnouncementData(message: 'Pizza & drinks are being served near the entrance 🍕', timeAgo: '8 min ago', emoji: '📢'),
    const _AnnouncementData(message: "Welcome to Sam's Birthday Bash! Get ready to party 🎉", timeAgo: '15 min ago', emoji: '🎉'),
  ];
  final _announcementCtrl = TextEditingController();
  String _selectedEmoji = '📢';
  bool _showEmojiPicker = false;

  // Hub – polls
  final List<_PollData> _polls = [
    const _PollData(question: 'What should we play next — karaoke or charades?', options: ['Karaoke', 'Charades'], emoji: '🎤'),
    const _PollData(question: 'Should we order more snacks?', options: ['Yes!', 'No'], emoji: '🍕'),
  ];
  bool _showAddPoll = false;
  int? _editingPollIndex;
  String _pollEmoji = '';
  final _pollQuestionCtrl = TextEditingController();
  final List<TextEditingController> _pollOptionCtrls = [
    TextEditingController(),
    TextEditingController(),
  ];

  // Schedule
  final List<_ScheduleItem> _scheduleItems = [
    const _ScheduleItem(time: '8:00 PM', title: 'Doors Open'),
    const _ScheduleItem(time: '9:00 PM', title: 'DJ Set Begins', description: 'Opening set by DJ Frost'),
    const _ScheduleItem(time: '10:30 PM', title: 'Cake Cutting 🎂', description: 'Happy Birthday Sam!'),
    const _ScheduleItem(time: '11:00 PM', title: 'Dance Floor Opens'),
    const _ScheduleItem(time: '1:00 AM', title: 'Last Song', description: 'Make your final vote count!'),
  ];
  bool _showAddSchedule = false;
  int? _editingScheduleIndex;
  TimeOfDay? _scheduleTime;
  final _scheduleTitleCtrl = TextEditingController();
  final _scheduleDescCtrl = TextEditingController();

  @override
  void dispose() {
    _announcementCtrl.dispose();
    _pollQuestionCtrl.dispose();
    for (final c in _pollOptionCtrls) {
      c.dispose();
    }
    _scheduleTitleCtrl.dispose();
    _scheduleDescCtrl.dispose();
    super.dispose();
  }

  // ---- Queue ---------------------------------------------------------------

  void _vote(int index) {
    setState(() {
      if (_votedSongIndex == index) {
        _queue[index].votes--;
        _votedSongIndex = -1;
      } else {
        if (_votedSongIndex != -1) _queue[_votedSongIndex].votes--;
        _queue[index].votes++;
        _votedSongIndex = index;
      }
    });
  }

  void _suggestSong() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _SuggestSongSheet(
        onSuggest: (song) {
          setState(() {
            _queue.add(_SongData(
              title: song.title,
              artist: song.artist,
              votes: 1,
              albumColor: song.albumColor,
            ));
          });
          Navigator.pop(context);
        },
      ),
    );
  }

  // ---- Hub – announcements -------------------------------------------------

  void _sendAnnouncement() {
    final text = _announcementCtrl.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _announcements.insert(0, _AnnouncementData(message: text, timeAgo: 'Just now', emoji: _selectedEmoji));
      _announcementCtrl.clear();
      _selectedEmoji = '📢';
      _showEmojiPicker = false;
    });
  }

  void _editAnnouncement(int index) {
    final a = _announcements[index];
    final ctrl = TextEditingController(text: a.message);
    String emoji = a.emoji;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          contentPadding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          title: const Text(
            'Edit Announcement',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _announcementEmojis.map((e) {
                  final sel = e == emoji;
                  return GestureDetector(
                    onTap: () => setDialogState(() => emoji = emoji == e ? '' : e),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: sel ? const Color(0xFFFCE4EC) : const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10),
                        border: sel ? Border.all(color: const Color(0xFFE26E80), width: 1.5) : null,
                      ),
                      child: Center(child: Text(e, style: const TextStyle(fontSize: 20))),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: ctrl,
                maxLines: 3,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                decoration: InputDecoration(
                  hintText: 'Announcement message...',
                  hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
                  filled: true,
                  fillColor: const Color(0xFFF5F5F5),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(ctx),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: const BorderSide(color: Color(0xFFE0E0E0)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF9E9E9E))),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        final text = ctrl.text.trim();
                        if (text.isEmpty) return;
                        setState(() {
                          _announcements[index] = _AnnouncementData(message: text, timeAgo: a.timeAgo, emoji: emoji);
                        });
                        Navigator.pop(ctx);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE26E80),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Save', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ).then((_) => ctrl.dispose());
  }

  void _deleteAnnouncement(int index) => setState(() => _announcements.removeAt(index));

  // ---- Hub – polls ---------------------------------------------------------

  void _addPollOption() {
    if (_pollOptionCtrls.length >= 5) return;
    setState(() => _pollOptionCtrls.add(TextEditingController()));
  }

  void _resetPollForm() {
    _pollQuestionCtrl.clear();
    for (final c in _pollOptionCtrls) {
      c.clear();
    }
    while (_pollOptionCtrls.length > 2) {
      _pollOptionCtrls.removeLast();
    }
  }

  void _createPoll() {
    final question = _pollQuestionCtrl.text.trim();
    final options = _pollOptionCtrls
        .map((c) => c.text.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    if (question.isEmpty || options.length < 2) return;
    final newPoll = _PollData(question: question, options: options, emoji: _pollEmoji);
    final editIdx = _editingPollIndex;
    _resetPollForm();
    setState(() {
      if (editIdx != null) {
        _polls[editIdx] = newPoll;
        _editingPollIndex = null;
      } else {
        _polls.add(newPoll);
      }
      _showAddPoll = false;
      _pollEmoji = '';
    });
  }

  void _cancelPoll() {
    _resetPollForm();
    setState(() {
      _showAddPoll = false;
      _editingPollIndex = null;
      _pollEmoji = '';
    });
  }

  void _editPoll(int index) {
    final poll = _polls[index];
    _pollQuestionCtrl.text = poll.question;
    while (_pollOptionCtrls.length > poll.options.length) {
      _pollOptionCtrls.removeLast();
    }
    while (_pollOptionCtrls.length < poll.options.length) {
      _pollOptionCtrls.add(TextEditingController());
    }
    for (int i = 0; i < poll.options.length; i++) {
      _pollOptionCtrls[i].text = poll.options[i];
    }
    setState(() {
      _editingPollIndex = index;
      _showAddPoll = true;
      _pollEmoji = poll.emoji;
    });
  }

  void _deletePoll(int index) => setState(() => _polls.removeAt(index));

  // ---- Schedule ------------------------------------------------------------

  Future<void> _pickScheduleTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduleTime ?? TimeOfDay.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: Color(0xFFE26E80),
            onPrimary: Colors.white,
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
          ),
          dialogTheme: const DialogThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(24)),
            ),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _scheduleTime = picked);
  }

  String get _formattedScheduleTime {
    if (_scheduleTime == null) return '--:-- --';
    final h = _scheduleTime!.hourOfPeriod == 0 ? 12 : _scheduleTime!.hourOfPeriod;
    final m = _scheduleTime!.minute.toString().padLeft(2, '0');
    final period = _scheduleTime!.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }

  void _addScheduleItem() {
    if (_scheduleTime == null || _scheduleTitleCtrl.text.trim().isEmpty) return;
    final item = _ScheduleItem(
      time: _formattedScheduleTime,
      title: _scheduleTitleCtrl.text.trim(),
      description: _scheduleDescCtrl.text.trim(),
    );
    final editIdx = _editingScheduleIndex;
    setState(() {
      if (editIdx != null) {
        _scheduleItems[editIdx] = item;
        _editingScheduleIndex = null;
      } else {
        _scheduleItems.add(item);
      }
      _scheduleItems.sort((a, b) => _compareScheduleTimes(a.time, b.time));
      _showAddSchedule = false;
      _scheduleTime = null;
      _scheduleTitleCtrl.clear();
      _scheduleDescCtrl.clear();
    });
  }

  int _compareScheduleTimes(String a, String b) {
    try {
      int parse(String t) {
        final parts = t.split(' ');
        final tp = parts[0].split(':');
        int h = int.parse(tp[0]);
        final int m = int.parse(tp[1]);
        if (parts[1] == 'PM' && h != 12) h += 12;
        if (parts[1] == 'AM' && h == 12) h = 0;
        return h * 60 + m;
      }
      return parse(a).compareTo(parse(b));
    } catch (_) {
      return 0;
    }
  }

  void _cancelAddSchedule() {
    setState(() {
      _showAddSchedule = false;
      _editingScheduleIndex = null;
      _scheduleTime = null;
      _scheduleTitleCtrl.clear();
      _scheduleDescCtrl.clear();
    });
  }

  void _editScheduleItem(int index) {
    final item = _scheduleItems[index];
    _scheduleTitleCtrl.text = item.title;
    _scheduleDescCtrl.text = item.description;
    try {
      final parts = item.time.split(' ');
      final tp = parts[0].split(':');
      int h = int.parse(tp[0]);
      final int m = int.parse(tp[1]);
      if (parts[1] == 'PM' && h != 12) h += 12;
      if (parts[1] == 'AM' && h == 12) h = 0;
      _scheduleTime = TimeOfDay(hour: h, minute: m);
    } catch (_) {}
    setState(() {
      _editingScheduleIndex = index;
      _showAddSchedule = true;
    });
  }

  void _deleteScheduleItem(int index) => setState(() => _scheduleItems.removeAt(index));

  void _endEvent() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: const BoxDecoration(color: Color(0xFFFFEBEE), shape: BoxShape.circle),
              child: const Icon(Icons.power_settings_new_rounded, color: Color(0xFFE26E80), size: 30),
            ),
            const SizedBox(height: 16),
            const Text(
              'End event?',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
            ),
            const SizedBox(height: 8),
            const Text(
              'This will close the room for all guests.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E)),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFFE0E0E0)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text('Cancel', style: TextStyle(color: Color(0xFF1A1A1A))),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE26E80),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: const Text(
                      'End Event',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---- Atmosphere row ------------------------------------------------------

  Widget _buildAtmosphereRow(List<String> vibes) {
    const grad = LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]);
    return Row(
      children: [
        const Text(
          'SUGGESTED VIBE',
          style: TextStyle(
            fontSize: 11, fontWeight: FontWeight.w700,
            color: Color(0xFF1A1A1A), letterSpacing: 1.4,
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
                  decoration: BoxDecoration(gradient: grad, borderRadius: BorderRadius.circular(22)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20.5)),
                    child: ShaderMask(
                      shaderCallback: (b) => grad.createShader(b),
                      blendMode: BlendMode.srcIn,
                      child: Text(v, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white)),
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

  // ---- Build ---------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    final roomCode = (args?['roomCode'] as String? ?? 'SAM25').toUpperCase();
    final eventTitle = args?['eventTitle'] as String? ?? "Sam's Birthday Bash";
    final isHost = args?['isHost'] as bool? ?? false;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      body: SafeArea(
        child: Column(
          children: [
            _Header(roomCode: roomCode, eventTitle: eventTitle, isHost: isHost),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    _buildNowPlayingCard(),
                    const SizedBox(height: 16),
                    _buildTabBar(),
                    const SizedBox(height: 16),
                    if (_selectedTab == 0) _buildQueueTab(isHost: isHost),
                    if (_selectedTab == 1) _buildHubTab(isHost: isHost),
                    if (_selectedTab == 2) _buildScheduleTab(isHost: isHost),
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

  // ---- Now Playing ---------------------------------------------------------

  Widget _buildNowPlayingCard() {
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
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: const Color(0xFF37203A),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.music_note, color: Colors.white54, size: 32),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Now Playing', style: TextStyle(fontSize: 12, color: Colors.white70)),
                    SizedBox(height: 4),
                    Text(
                      'Blinding Lights',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'The Weeknd',
                      style: TextStyle(fontSize: 13, color: Colors.white70),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: () => setState(() => _isPaused = !_isPaused),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _isPaused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: const LinearProgressIndicator(
              value: 0.53,
              backgroundColor: Colors.white30,
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 6),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('1:41', style: TextStyle(fontSize: 11, color: Colors.white70)),
              Text('3:23', style: TextStyle(fontSize: 11, color: Colors.white70)),
            ],
          ),
        ],
      ),
    );
  }

  // ---- Tab bar -------------------------------------------------------------

  Widget _buildTabBar() {
    const tabs = ['Queue', 'Hub', 'Schedule'];
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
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
                      ? [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8, offset: const Offset(0, 2))]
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

  // ---- Queue tab -----------------------------------------------------------

  Widget _buildQueueTab({required bool isHost}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Host control tile
        if (isHost) GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ManagePlaylistScreen()),
          ),
          child: Container(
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
                Icon(Icons.queue_music_rounded, color: Color(0xFFD2A756), size: 20),
                SizedBox(width: 10),
                Text(
                  'Manage Playlist',
                  style: TextStyle(color: Color(0xFFD2A756), fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        if (isHost) const SizedBox(height: 12),
        GradientButton(
          label: 'Suggest a Song',
          onPressed: _suggestSong,
          icon: const Icon(Icons.add, color: Colors.white, size: 18),
        ),
        const SizedBox(height: 16),
        _buildAtmosphereRow(['Party']),
        const SizedBox(height: 20),
        const Text(
          'UP NEXT',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF9E9E9E), letterSpacing: 1.2),
        ),
        const SizedBox(height: 10),
        ...List.generate(
          _queue.length,
          (i) => _SongRow(rank: i + 1, song: _queue[i], voted: _votedSongIndex == i, onVote: () => _vote(i)),
        ),
      ],
    );
  }

  // ---- Hub tab -------------------------------------------------------------

  Widget _buildHubTab({required bool isHost}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(icon: Icons.campaign_rounded, label: 'ANNOUNCEMENTS'),
        const SizedBox(height: 12),
        if (isHost) Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Emoji selector button
            GestureDetector(
              onTap: () => setState(() => _showEmojiPicker = !_showEmojiPicker),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _showEmojiPicker ? const Color(0xFFE26E80) : const Color(0xFFE8E8E8),
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(_selectedEmoji, style: const TextStyle(fontSize: 22)),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                child: TextField(
                  controller: _announcementCtrl,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                  decoration: const InputDecoration(
                    hintText: 'Post an announcement...',
                    hintStyle: TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  ),
                  onSubmitted: (_) => _sendAnnouncement(),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _sendAnnouncement,
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 18),
              ),
            ),
          ],
        ),
        // Inline emoji picker
        if (isHost) AnimatedSize(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          child: _showEmojiPicker
              ? Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFF0F0F0)),
                    ),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _announcementEmojis.map((e) {
                        final isSelected = e == _selectedEmoji;
                        return GestureDetector(
                          onTap: () => setState(() {
                            _selectedEmoji = e;
                            _showEmojiPicker = false;
                          }),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isSelected ? const Color(0xFFFCE4EC) : const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(10),
                              border: isSelected
                                  ? Border.all(color: const Color(0xFFE26E80), width: 1.5)
                                  : null,
                            ),
                            child: Center(child: Text(e, style: const TextStyle(fontSize: 22))),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        const SizedBox(height: 12),
        if (_announcements.isEmpty)
          const _EmptyPlaceholder(icon: Icons.campaign_outlined, text: 'No announcements yet')
        else
          ..._announcements.asMap().entries.map(
            (e) => _AnnouncementItem(
              message: e.value.message,
              timeAgo: e.value.timeAgo,
              emoji: e.value.emoji,
              isHost: isHost,
              onEdit: () => _editAnnouncement(e.key),
              onDelete: () => _deleteAnnouncement(e.key),
            ),
          ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionHeader(icon: Icons.how_to_vote_rounded, label: 'POLLS'),
            if (isHost)
              GestureDetector(
                onTap: _showAddPoll ? _cancelPoll : () => setState(() => _showAddPoll = true),
                child: Row(
                  children: [
                    Icon(_showAddPoll ? Icons.close : Icons.add, size: 14, color: const Color(0xFFE26E80)),
                    const SizedBox(width: 4),
                    Text(
                      _showAddPoll ? 'Cancel' : 'New poll',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFE26E80)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (_showAddPoll) ...[
          const SizedBox(height: 12),
          _PollCreateForm(
            questionCtrl: _pollQuestionCtrl,
            optionCtrls: _pollOptionCtrls,
            canAddOption: _pollOptionCtrls.length < 5,
            onAddOption: _addPollOption,
            onCreate: _createPoll,
            actionLabel: _editingPollIndex != null ? 'Save changes' : 'Create poll',
            selectedEmoji: _pollEmoji,
            onEmojiChanged: (e) => setState(() => _pollEmoji = _pollEmoji == e ? '' : e),
          ),
        ],
        const SizedBox(height: 12),
        if (_polls.isEmpty)
          const _EmptyPlaceholder(icon: Icons.poll_outlined, text: 'No polls yet')
        else
          ..._polls.asMap().entries.map(
            (e) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PollItem(
                key: ValueKey(e.key),
                question: e.value.question,
                options: e.value.options,
                initialVotes: List.filled(e.value.options.length, 0),
                emoji: e.value.emoji,
                isHost: isHost,
                onEdit: () => _editPoll(e.key),
                onDelete: () => _deletePoll(e.key),
              ),
            ),
          ),
      ],
    );
  }

  // ---- Schedule tab --------------------------------------------------------

  Widget _buildScheduleTab({required bool isHost}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _SectionHeader(icon: Icons.access_time_rounded, label: 'EVENT SCHEDULE'),
            if (isHost)
              GestureDetector(
                onTap: _showAddSchedule ? _cancelAddSchedule : () => setState(() => _showAddSchedule = true),
                child: Row(
                  children: [
                    Icon(_showAddSchedule ? Icons.close : Icons.add, size: 14, color: const Color(0xFFE26E80)),
                    const SizedBox(width: 4),
                    Text(
                      _showAddSchedule ? 'Cancel' : 'Add item',
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFE26E80)),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (isHost && _showAddSchedule) ...[
          const SizedBox(height: 12),
          _ScheduleAddForm(
            time: _formattedScheduleTime,
            onPickTime: _pickScheduleTime,
            titleCtrl: _scheduleTitleCtrl,
            descCtrl: _scheduleDescCtrl,
            onAdd: _addScheduleItem,
            actionLabel: _editingScheduleIndex != null ? 'Save changes' : 'Add to schedule',
          ),
        ],
        const SizedBox(height: 12),
        if (_scheduleItems.isEmpty)
          const _EmptyPlaceholder(
            icon: Icons.calendar_month_outlined,
            text: 'No schedule items yet',
            subtitle: 'Add timeline moments for your guests.',
          )
        else
          ..._scheduleItems.asMap().entries.map(
            (e) => _ScheduleRow(
              item: e.value,
              isHost: isHost,
              onEdit: () => _editScheduleItem(e.key),
              onDelete: () => _deleteScheduleItem(e.key),
            ),
          ),
        if (isHost) ...[
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _endEvent,
            icon: const Icon(Icons.power_settings_new_rounded, size: 18, color: Color(0xFFE26E80)),
            label: const Text(
              'End event',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFFE26E80)),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: const BorderSide(color: Color(0xFFE26E80), width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
          ),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Header
// ---------------------------------------------------------------------------

class _Header extends StatelessWidget {
  const _Header({required this.roomCode, required this.eventTitle, required this.isHost});
  final String roomCode;
  final String eventTitle;
  final bool isHost;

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
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      eventTitle,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  const Icon(Icons.people_outline, size: 18, color: Color(0xFF9E9E9E)),
                  const SizedBox(width: 4),
                  const Text(
                    '0',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                  ),
                  const SizedBox(width: 10),
                  GestureDetector(
                    onTap: () => showAuthModal(context),
                    child: Consumer<AuthProvider>(
                      builder: (_, auth, __) => Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: auth.isAuthenticated ? const Color(0xFFE26E80) : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: const Color(0xFFE0E0E0)),
                        ),
                        child: Icon(
                          auth.isAuthenticated ? Icons.person : Icons.person_outline,
                          size: 18,
                          color: auth.isAuthenticated ? Colors.white : const Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (isHost) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 12),
                      SizedBox(width: 4),
                      Text(
                        'HOST',
                        style: TextStyle(
                          fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: roomCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text('Room code copied!'),
                        backgroundColor: const Color(0xFFE26E80),
                        behavior: SnackBarBehavior.floating,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8E8ED),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          roomCode,
                          style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF6E6E73), letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.copy_rounded, size: 13, color: Color(0xFF9E9E9E)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Song row
// ---------------------------------------------------------------------------

class _SongRow extends StatelessWidget {
  const _SongRow({required this.rank, required this.song, required this.voted, required this.onVote});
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
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            SizedBox(
              width: 18,
              child: Text(
                '$rank',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF9E9E9E)),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: song.albumColor, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.music_note, color: Colors.white54, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    song.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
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
// Schedule row
// ---------------------------------------------------------------------------

class _ScheduleRow extends StatelessWidget {
  const _ScheduleRow({required this.item, this.isHost = false, this.onEdit, this.onDelete});
  final _ScheduleItem item;
  final bool isHost;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xFFFFE4E8), borderRadius: BorderRadius.circular(10)),
              child: Text(
                item.time,
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFFE26E80)),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                  ),
                  if (item.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(item.description, style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                  ],
                ],
              ),
            ),
            if (isHost) ...[
              GestureDetector(
                onTap: onEdit,
                child: const Icon(Icons.edit_outlined, size: 18, color: Color(0xFF9E9E9E)),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: onDelete,
                child: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFBDBDBD)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Section header
// ---------------------------------------------------------------------------

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.icon, required this.label});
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
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A), letterSpacing: 1.2),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Announcement item
// ---------------------------------------------------------------------------

class _AnnouncementItem extends StatelessWidget {
  const _AnnouncementItem({
    required this.message,
    required this.timeAgo,
    required this.emoji,
    this.isHost = false,
    this.onEdit,
    this.onDelete,
  });
  final String message;
  final String timeAgo;
  final String emoji;
  final bool isHost;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 4,
              height: 64,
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
              child: Text(emoji, style: const TextStyle(fontSize: 22)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 12, 14, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A)),
                    ),
                    const SizedBox(height: 4),
                    Text(timeAgo, style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                  ],
                ),
              ),
            ),
            if (isHost)
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 10, 10, 0),
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: onEdit,
                      child: const Icon(Icons.edit_outlined, size: 16, color: Color(0xFF9E9E9E)),
                    ),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: onDelete,
                      child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFBDBDBD)),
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
// Poll item
// ---------------------------------------------------------------------------

class _PollItem extends StatefulWidget {
  const _PollItem({
    super.key,
    required this.question,
    required this.options,
    required this.initialVotes,
    this.emoji = '',
    this.isHost = false,
    this.onEdit,
    this.onDelete,
  });
  final String question;
  final List<String> options;
  final List<int> initialVotes;
  final String emoji;
  final bool isHost;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  State<_PollItem> createState() => _PollItemState();
}

class _PollItemState extends State<_PollItem> {
  late final List<int> _votes;
  int _selected = -1;

  @override
  void initState() {
    super.initState();
    _votes = List<int>.from(widget.initialVotes);
  }

  void _vote(int index) {
    setState(() {
      if (_selected == index) {
        // deselect
        _votes[index]--;
        _selected = -1;
      } else {
        // switch or first vote
        if (_selected != -1) _votes[_selected]--;
        _votes[index]++;
        _selected = index;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = _votes.fold(0, (a, b) => a + b);
    final hasVoted = _selected != -1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (widget.emoji.isNotEmpty) ...[
                Text(widget.emoji, style: const TextStyle(fontSize: 18)),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  widget.question,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                ),
              ),
              if (widget.isHost) ...[
                GestureDetector(
                  onTap: widget.onEdit,
                  child: const Icon(Icons.edit_outlined, size: 17, color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: widget.onDelete,
                  child: const Icon(Icons.delete_outline_rounded, size: 17, color: Color(0xFFBDBDBD)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(widget.options.length, (i) {
            final pct = total == 0 ? 0.0 : _votes[i] / total;
            final isSelected = _selected == i;
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GestureDetector(
                onTap: () => _vote(i),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Container(
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? const Color(0xFFE26E80) : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Stack(
                      children: [
                        if (hasVoted)
                          FractionallySizedBox(
                            widthFactor: pct,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isSelected
                                      ? [
                                          const Color(0xFFE26E80).withValues(alpha: 0.18),
                                          const Color(0xFFD2A756).withValues(alpha: 0.18),
                                        ]
                                      : [const Color(0xFFE8E8E8), const Color(0xFFE8E8E8)],
                                ),
                              ),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.options[i],
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                                    color: isSelected ? const Color(0xFFE26E80) : const Color(0xFF1A1A1A),
                                  ),
                                ),
                              ),
                              if (hasVoted)
                                Text(
                                  '${(pct * 100).round()}%',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected ? const Color(0xFFE26E80) : const Color(0xFF9E9E9E),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
          if (hasVoted)
            Text('$total votes', style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Empty placeholder
// ---------------------------------------------------------------------------

class _EmptyPlaceholder extends StatelessWidget {
  const _EmptyPlaceholder({required this.icon, required this.text, this.subtitle});
  final IconData icon;
  final String text;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          Text(text, style: const TextStyle(fontSize: 14, color: Color(0xFF9E9E9E))),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(subtitle!, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, color: Color(0xFFBBBBBB))),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Poll create form
// ---------------------------------------------------------------------------

class _PollCreateForm extends StatelessWidget {
  const _PollCreateForm({
    required this.questionCtrl,
    required this.optionCtrls,
    required this.canAddOption,
    required this.onAddOption,
    required this.onCreate,
    this.actionLabel = 'Create poll',
    this.selectedEmoji = '',
    this.onEmojiChanged,
  });
  final TextEditingController questionCtrl;
  final List<TextEditingController> optionCtrls;
  final bool canAddOption;
  final VoidCallback onAddOption;
  final VoidCallback onCreate;
  final String actionLabel;
  final String selectedEmoji;
  final ValueChanged<String>? onEmojiChanged;

  static const _emojis = [
    '🎉', '🎤', '🎵', '🍕', '🍻', '🎂', '💃', '🕺',
    '🏆', '🔥', '❤️', '✨', '🙌', '😂', '🎊', '⚡',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _emojis.map((e) {
              final sel = e == selectedEmoji;
              return GestureDetector(
                onTap: () => onEmojiChanged?.call(e),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: sel ? const Color(0xFFFCE4EC) : const Color(0xFFF5F5F5),
                    borderRadius: BorderRadius.circular(10),
                    border: sel ? Border.all(color: const Color(0xFFE26E80), width: 1.5) : null,
                  ),
                  child: Center(child: Text(e, style: const TextStyle(fontSize: 19))),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          _InlineTextField(controller: questionCtrl, hint: 'What should we play next?'),
          const SizedBox(height: 10),
          ...List.generate(
            optionCtrls.length,
            (i) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _InlineTextField(controller: optionCtrls[i], hint: 'Option ${i + 1}'),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: canAddOption ? onAddOption : null,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: canAddOption ? const Color(0xFFE0E0E0) : Colors.transparent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, size: 16, color: canAddOption ? const Color(0xFF1A1A1A) : const Color(0xFFBBBBBB)),
                      const SizedBox(width: 4),
                      Text(
                        'Add option',
                        style: TextStyle(
                          fontSize: 14,
                          color: canAddOption ? const Color(0xFF1A1A1A) : const Color(0xFFBBBBBB),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: GradientButton(label: actionLabel, onPressed: onCreate)),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Schedule add form
// ---------------------------------------------------------------------------

class _ScheduleAddForm extends StatelessWidget {
  const _ScheduleAddForm({
    required this.time,
    required this.onPickTime,
    required this.titleCtrl,
    required this.descCtrl,
    required this.onAdd,
    this.actionLabel = 'Add to schedule',
  });
  final String time;
  final VoidCallback onPickTime;
  final TextEditingController titleCtrl;
  final TextEditingController descCtrl;
  final VoidCallback onAdd;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    final isPlaceholder = time == '--:-- --';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GestureDetector(
            onTap: onPickTime,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      time,
                      style: TextStyle(fontSize: 14, color: isPlaceholder ? const Color(0xFFBBBBBB) : const Color(0xFF1A1A1A)),
                    ),
                  ),
                  const Icon(Icons.access_time_rounded, size: 18, color: Color(0xFF9E9E9E)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _InlineTextField(controller: titleCtrl, hint: 'Cake Cutting'),
          const SizedBox(height: 10),
          _InlineTextField(controller: descCtrl, hint: 'Description (optional)'),
          const SizedBox(height: 14),
          GradientButton(label: actionLabel, onPressed: onAdd),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shared inline text field
// ---------------------------------------------------------------------------

class _InlineTextField extends StatelessWidget {
  const _InlineTextField({required this.controller, required this.hint});
  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: const Color(0xFFF5F5F5), borderRadius: BorderRadius.circular(12)),
      child: TextField(
        controller: controller,
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Suggest song sheet
// ---------------------------------------------------------------------------

class _SuggestSongSheet extends StatefulWidget {
  const _SuggestSongSheet({required this.onSuggest});
  final ValueChanged<_MockSong> onSuggest;

  @override
  State<_SuggestSongSheet> createState() => _SuggestSongSheetState();
}

class _SuggestSongSheetState extends State<_SuggestSongSheet> {
  final _searchCtrl = TextEditingController();
  List<_MockSong> _filtered = _mockSongs;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _filter(String q) {
    final lower = q.toLowerCase();
    setState(() {
      _filtered = _mockSongs
          .where((s) => s.title.toLowerCase().contains(lower) || s.artist.toLowerCase().contains(lower))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 14),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Suggest a Song',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              decoration: BoxDecoration(color: const Color(0xFFF0F0F0), borderRadius: BorderRadius.circular(14)),
              child: TextField(
                controller: _searchCtrl,
                onChanged: _filter,
                style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A)),
                decoration: const InputDecoration(
                  hintText: 'Search songs or artists...',
                  hintStyle: TextStyle(fontSize: 14, color: Color(0xFFBBBBBB)),
                  border: InputBorder.none,
                  prefixIcon: Icon(Icons.search_rounded, size: 18, color: Color(0xFF9E9E9E)),
                  contentPadding: EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 300,
            child: _filtered.isEmpty
                ? const Center(
                    child: Text('No songs found', style: TextStyle(fontSize: 14, color: Color(0xFF9E9E9E))),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: _filtered.length,
                    itemBuilder: (_, i) {
                      final song = _filtered[i];
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: song.albumColor, borderRadius: BorderRadius.circular(8)),
                          child: const Icon(Icons.music_note, color: Colors.white54, size: 22),
                        ),
                        title: Text(
                          song.title,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)),
                        ),
                        subtitle: Text(song.artist, style: const TextStyle(fontSize: 12, color: Color(0xFF9E9E9E))),
                        trailing: GestureDetector(
                          onTap: () => widget.onSuggest(song),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFFE26E80), Color(0xFFD2A756)]),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              'Add',
                              style: TextStyle(fontSize: 13, color: Colors.white, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
