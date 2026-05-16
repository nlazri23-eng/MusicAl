import 'package:flutter/material.dart';

class _Event {
  final String eventName;
  final String venueName;
  final DateTime date;
  final int attendees;
  final bool isLive;

  _Event({
    required this.eventName,
    required this.venueName,
    required this.date,
    required this.attendees,
    this.isLive = false,
  });
}

final _mockEvents = [
  _Event(
    eventName: 'Rooftop Rave 2026',
    venueName: 'Sky Lounge',
    date: DateTime(2026, 5, 11),
    attendees: 47,
    isLive: true,
  ),
  _Event(
    eventName: 'Summer Kickoff Party',
    venueName: 'The Loft Bar',
    date: DateTime(2026, 4, 28),
    attendees: 132,
  ),
  _Event(
    eventName: "New Year's Eve Bash",
    venueName: 'Sky Lounge',
    date: DateTime(2025, 12, 31),
    attendees: 215,
  ),
  _Event(
    eventName: 'Friday Night Vibes',
    venueName: 'Café Besa',
    date: DateTime(2025, 11, 12),
    attendees: 89,
  ),
  _Event(
    eventName: 'Back to School Bash',
    venueName: 'The Loft Bar',
    date: DateTime(2025, 9, 5),
    attendees: 63,
  ),
];

const _monthAbbr = [
  'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
  'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
];

String _fmtDate(DateTime d) =>
    '${d.day} ${_monthAbbr[d.month - 1]} ${d.year}';

class HostedEventsScreen extends StatelessWidget {
  const HostedEventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Hosted Events',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_mockEvents.length} events hosted',
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF9E9E9E)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                itemCount: _mockEvents.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _EventCard(event: _mockEvents[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  const _EventCard({required this.event});

  final _Event event;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 50,
            height: 54,
            decoration: BoxDecoration(
              color: event.isLive
                  ? const Color(0xFFFCE8EB)
                  : const Color(0xFFEDE6FA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: event.isLive
                  ? [
                      const Icon(Icons.circle,
                          size: 8, color: Color(0xFFE26E80)),
                      const SizedBox(height: 2),
                      const Text(
                        'NOW',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFE26E80),
                        ),
                      ),
                    ]
                  : [
                      Text(
                        '${event.date.day}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF6C3FC5),
                        ),
                      ),
                      Text(
                        _monthAbbr[event.date.month - 1],
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF6C3FC5),
                        ),
                      ),
                    ],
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
                        event.eventName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                    ),
                    if (event.isLive) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE26E80),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'LIVE',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  event.venueName,
                  style: const TextStyle(
                      fontSize: 13, color: Color(0xFF9E9E9E)),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.people_outline_rounded,
                        size: 14, color: Color(0xFF9E9E9E)),
                    const SizedBox(width: 4),
                    Text(
                      '${event.attendees} attendees',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF9E9E9E)),
                    ),
                    if (!event.isLive) ...[
                      const SizedBox(width: 12),
                      const Icon(Icons.calendar_today_outlined,
                          size: 12, color: Color(0xFF9E9E9E)),
                      const SizedBox(width: 4),
                      Text(
                        _fmtDate(event.date),
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF9E9E9E)),
                      ),
                    ],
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
