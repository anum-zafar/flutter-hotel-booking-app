import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1A5276),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A5276), Color(0xFF154360), Color(0xFF0E2F44)],
                  ),
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.12),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.2),
                            width: 2,
                          ),
                        ),
                        child: const Icon(Icons.hotel, size: 40, color: Colors.white),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Hotel & Guest House Booking',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kaghan & Shogran',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 14,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _InfoCard(
                    icon: Icons.info_outline,
                    title: 'About Us',
                    content:
                        'We operate premium guest houses and hotel rooms across two of Pakistan\'s most beautiful mountain destinations — Kaghan and Shogran. With 42 rooms across multiple categories, we offer affordable to luxury stays for every traveler.',
                  ),
                  _InfoCard(
                    icon: Icons.location_on_outlined,
                    title: 'Our Locations',
                    content:
                        'Kaghan Valley — Known for its scenic lakes and lush green landscape in Khyber Pakhtunkhwa.\n\nShogran — A beautiful hill station offering stunning views of Makra Peak and the surrounding meadows.',
                  ),
                  _InfoCard(
                    icon: Icons.king_bed_outlined,
                    title: 'Room Categories',
                    content:
                        '• Basic — Comfortable rooms starting at Rs 3,000/night\n• VIP — Premium rooms with enhanced amenities from Rs 6,000/night\n• Deluxe — Luxury suites with panoramic views from Rs 10,000/night',
                  ),
                  _InfoCard(
                    icon: Icons.policy_outlined,
                    title: 'Cancellation Policy',
                    content:
                        '• Cancellation 3+ days before check-in: 100% refund\n• Cancellation 2 days before check-in: 50% refund\n• Cancellation 1 day before or less: No refund',
                  ),
                  _InfoCard(
                    icon: Icons.support_agent_outlined,
                    title: 'Contact',
                    content:
                        'For on-call bookings or inquiries, please contact the branch manager at your selected location directly. Our staff is available to assist you with reservations.',
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEBF5FB),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: const Color(0xFF1A5276)),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A5276),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              height: 1.6,
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }
}
