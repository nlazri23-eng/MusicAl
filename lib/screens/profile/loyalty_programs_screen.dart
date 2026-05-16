import 'package:flutter/material.dart';

class _Program {
  final String venueName;
  final String venueType;
  final int currentPoints;
  final Color accentColor;
  final Color lightColor;
  final int visitCount;
  final String lastVisit;

  const _Program({
    required this.venueName,
    required this.venueType,
    required this.currentPoints,
    required this.accentColor,
    required this.lightColor,
    required this.visitCount,
    required this.lastVisit,
  });
}

const _mockPrograms = [
  _Program(
    venueName: 'Iron Pulse Gym',
    venueType: 'Gym',
    currentPoints: 340,
    accentColor: Color(0xFF6C3FC5),
    lightColor: Color(0xFFEDE6FA),
    visitCount: 15,
    lastVisit: '10.03.2026',
  ),
  _Program(
    venueName: 'Sky Lounge',
    venueType: 'Lounge',
    currentPoints: 180,
    accentColor: Color(0xFFE26E80),
    lightColor: Color(0xFFFCE8EB),
    visitCount: 8,
    lastVisit: '28.04.2026',
  ),
  _Program(
    venueName: 'The Loft Bar',
    venueType: 'Bar',
    currentPoints: 75,
    accentColor: Color(0xFFD2A756),
    lightColor: Color(0xFFFBF3E3),
    visitCount: 5,
    lastVisit: '02.04.2026',
  ),
  _Program(
    venueName: 'Café Besa',
    venueType: 'Café',
    currentPoints: 210,
    accentColor: Color(0xFF2CB67D),
    lightColor: Color(0xFFE3F5ED),
    visitCount: 12,
    lastVisit: '25.03.2026',
  ),
];

class LoyaltyProgramsScreen extends StatelessWidget {
  const LoyaltyProgramsScreen({super.key});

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
                    'Loyalty Programs',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_mockPrograms.length} programs joined',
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
                itemCount: _mockPrograms.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) =>
                    _ProgramCard(program: _mockPrograms[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.program});

  final _Program program;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  program.venueName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A1A1A),
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: program.lightColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  program.venueType,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: program.accentColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.star_rounded, size: 18, color: program.accentColor),
              const SizedBox(width: 6),
              Text(
                '${program.currentPoints} pts',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: program.accentColor,
                ),
              ),
              const Spacer(),
              const Text(
                'points balance',
                style: TextStyle(fontSize: 12, color: Color(0xFF9E9E9E)),
              ),
            ],
          ),
          const Divider(height: 16, color: Color(0xFFF0F0F0)),
          Row(
            children: [
              const Icon(Icons.place_outlined,
                  size: 13, color: Color(0xFF9E9E9E)),
              const SizedBox(width: 4),
              Text(
                '${program.visitCount} visits',
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF9E9E9E)),
              ),
              const Spacer(),
              const Icon(Icons.access_time_outlined,
                  size: 13, color: Color(0xFF9E9E9E)),
              const SizedBox(width: 4),
              Text(
                'Last: ${program.lastVisit}',
                style: const TextStyle(
                    fontSize: 12, color: Color(0xFF9E9E9E)),
              ),
            ],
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
