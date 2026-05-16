import 'package:flutter/material.dart';

class _NotifData {
  final String venueName;
  final String title;
  final String body;
  final String timeAgo;
  bool isRead;
  bool isExpanded = false;

  _NotifData({
    required this.venueName,
    required this.title,
    required this.body,
    required this.timeAgo,
    this.isRead = false,
  });
}

List<_NotifData> _buildMock() => [
      _NotifData(
        venueName: 'Iron Pulse Gym',
        title: 'New challenge unlocked! 💪',
        body:
            'Complete 10 visits this month to earn a free guest pass. You\'re at 7 — keep it up!',
        timeAgo: '2 hours ago',
      ),
      _NotifData(
        venueName: 'Sky Lounge',
        title: 'Happy Hour extended! 🍹',
        body:
            'This Friday we\'re extending happy hour till midnight. Show your loyalty card for an extra drink on us.',
        timeAgo: 'Yesterday',
      ),
      _NotifData(
        venueName: 'The Loft Bar',
        title: 'VIP night is back!',
        body:
            'Our monthly VIP event is this Saturday. As a loyalty member, you\'re automatically on the guest list.',
        timeAgo: '2 days ago',
      ),
      _NotifData(
        venueName: 'Café Besa',
        title: 'Thanks for your review! ☕',
        body:
            'Your 5-star review means the world to us. You\'ve been rewarded 10 bonus points added to your loyalty balance.',
        timeAgo: '3 days ago',
        isRead: true,
      ),
      _NotifData(
        venueName: 'Iron Pulse Gym',
        title: 'Weekend warrior bonus! 🏆',
        body:
            'You visited us 3 weekends in a row — impressive! We\'ve added 20 bonus points to your account.',
        timeAgo: '5 days ago',
        isRead: true,
      ),
      _NotifData(
        venueName: 'Sky Lounge',
        title: 'New spring cocktail menu 🍸',
        body:
            'Our spring cocktail menu is here — loyalty members get an exclusive preview this weekend. Ask for the "MusicAL Special"!',
        timeAgo: '1 week ago',
        isRead: true,
      ),
    ];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final List<_NotifData> _items = _buildMock();

  int get _unreadCount => _items.where((n) => !n.isRead).length;

  void _toggle(int index) {
    setState(() {
      _items[index].isExpanded = !_items[index].isExpanded;
      if (_items[index].isExpanded) _items[index].isRead = true;
    });
  }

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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Notifications',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  if (_unreadCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE53935),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$_unreadCount new',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                itemCount: _items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _NotifCard(
                  item: _items[i],
                  onTap: () => _toggle(i),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifCard extends StatelessWidget {
  const _NotifCard({required this.item, required this.onTap});

  final _NotifData item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: item.isRead
                            ? const Color(0xFFE0E0E0)
                            : const Color(0xFFE26E80),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.venueName,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF9E9E9E),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: item.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: const Color(0xFF1A1A1A),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        item.timeAgo,
                        style: const TextStyle(
                            fontSize: 11, color: Color(0xFF9E9E9E)),
                      ),
                      const SizedBox(height: 4),
                      Icon(
                        item.isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        size: 18,
                        color: const Color(0xFF9E9E9E),
                      ),
                    ],
                  ),
                ],
              ),
              if (item.isExpanded) ...[
                const SizedBox(height: 10),
                Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: Text(
                    item.body,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF5A5A5A),
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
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
