import 'package:flutter/material.dart';

class _MockReview {
  final String venueName;
  final double rating;
  final String date;
  final String comment;
  final String? venueReply;
  final String? replyDate;
  bool isExpanded = false;

  _MockReview({
    required this.venueName,
    required this.rating,
    required this.date,
    required this.comment,
    this.venueReply,
    this.replyDate,
  });
}

List<_MockReview> _buildMock() => [
      _MockReview(
        venueName: 'Sky Lounge',
        rating: 5,
        date: '28.04.2026',
        comment:
            'Absolutely stunning rooftop view. The cocktails are creative and well-crafted — the passion fruit mojito was a highlight. The music selection perfectly matched the vibe. Would definitely recommend for a special night out.',
        venueReply:
            'Thank you so much for your kind words! We hope to see you again soon. 🍸',
        replyDate: '29.04.2026',
      ),
      _MockReview(
        venueName: 'The Loft Bar',
        rating: 3,
        date: '02.04.2026',
        comment:
            'Decent vibe but gets a bit too crowded on weekends. Service can be slow when it\'s packed. The music was great though — loved the DJ set around midnight.',
      ),
      _MockReview(
        venueName: 'Café Besa',
        rating: 5,
        date: '25.03.2026',
        comment:
            'My go-to spot for a morning coffee. The baristas know their craft, and the cozy setting makes it perfect for working or catching up with friends. The loyalty perks are a great bonus.',
        venueReply: 'We love having you here! Your loyalty means everything to us. ☕',
        replyDate: '26.03.2026',
      ),
      _MockReview(
        venueName: 'Iron Pulse Gym',
        rating: 4,
        date: '14.03.2026',
        comment:
            'Great atmosphere and solid equipment. The staff is super friendly and always ready to assist. The curated workout playlist keeps the energy high throughout the session.',
      ),
    ];

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  final List<_MockReview> _reviews = _buildMock();

  void _toggle(int index) {
    setState(() => _reviews[index].isExpanded = !_reviews[index].isExpanded);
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'My Reviews',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_reviews.length} reviews left',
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
                itemCount: _reviews.length,
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemBuilder: (_, i) => _ReviewCard(
                  review: _reviews[i],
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

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.onTap});

  final _MockReview review;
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
                  Expanded(
                    child: Text(
                      review.venueName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  ),
                  Text(
                    review.date,
                    style: const TextStyle(
                        fontSize: 12, color: Color(0xFF9E9E9E)),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    review.isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: const Color(0xFF9E9E9E),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _StarRow(rating: review.rating),
              const SizedBox(height: 10),
              Text(
                review.comment,
                maxLines: review.isExpanded ? null : 2,
                overflow: review.isExpanded
                    ? TextOverflow.visible
                    : TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF5A5A5A),
                  height: 1.5,
                ),
              ),
              if (review.isExpanded && review.venueReply != null) ...[
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBF3E3),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFF5D98C)),
                  ),
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.storefront_rounded,
                              size: 13, color: Color(0xFFD2A756)),
                          const SizedBox(width: 5),
                          const Text(
                            'Venue reply',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFD2A756),
                            ),
                          ),
                          const Spacer(),
                          if (review.replyDate != null)
                            Text(
                              review.replyDate!,
                              style: const TextStyle(
                                  fontSize: 11, color: Color(0xFF9E9E9E)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        review.venueReply!,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF5A5A5A),
                          height: 1.45,
                        ),
                      ),
                    ],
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

class _StarRow extends StatelessWidget {
  const _StarRow({required this.rating});

  final double rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(5, (i) {
        final pos = i + 1;
        IconData icon;
        if (pos <= rating.floor()) {
          icon = Icons.star_rounded;
        } else if (pos - 0.5 <= rating) {
          icon = Icons.star_half_rounded;
        } else {
          icon = Icons.star_outline_rounded;
        }
        return Icon(
          icon,
          size: 18,
          color: pos <= rating
              ? const Color(0xFFF5A623)
              : const Color(0xFFE0E0E0),
        );
      }),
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
