import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../models/booking.dart';
import '../../models/user_profile.dart';
import '../../services/auth_service.dart';
import '../../services/booking_service.dart';

class ManagerHomeScreen extends StatefulWidget {
  const ManagerHomeScreen({super.key});

  @override
  State<ManagerHomeScreen> createState() => _ManagerHomeScreenState();
}

class _ManagerHomeScreenState extends State<ManagerHomeScreen> {
  UserProfile? _profile;
  List<Booking> _bookings = [];
  bool _loading = true;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final profile = await AuthService.getCurrentProfile();
    setState(() => _profile = profile);
    await _loadBookings();
  }

  Future<void> _loadBookings() async {
    setState(() => _loading = true);
    try {
      final bookings = await BookingService.getManagerBookings();
      setState(() {
        _bookings = bookings;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  List<Booking> get _filtered {
    if (_filter == 'all') return _bookings;
    return _bookings.where((b) => b.status == _filter).toList();
  }

  int _count(String status) =>
      status == 'all' ? _bookings.length : _bookings.where((b) => b.status == status).length;

  @override
  Widget build(BuildContext context) {
    final branchLabel = _profile?.branch == 'kaghan' ? 'Kaghan' : 'Shogran';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final exit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Exit App?'),
            content: const Text('Are you sure you want to close the app?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('No'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Yes, Exit'),
              ),
            ],
          ),
        );
        if (exit == true && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Manager Dashboard'),
            if (_profile != null)
              Text(
                '$branchLabel Branch',
                style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7)),
              ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadBookings,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await AuthService.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadBookings,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                    child: Row(
                      children: [
                        _StatCard('Total', _count('all'), Colors.blueGrey, Icons.list_alt),
                        const SizedBox(width: 8),
                        _StatCard('Pending', _count('pending'), Colors.orange, Icons.hourglass_top),
                        const SizedBox(width: 8),
                        _StatCard('Confirmed', _count('confirmed'), Colors.green, Icons.check_circle),
                        const SizedBox(width: 8),
                        _StatCard('Rejected', _count('rejected'), Colors.red, Icons.cancel),
                      ],
                    ),
                  ),

                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        for (final entry in [
                          ('all', 'All'),
                          ('pending', 'Pending'),
                          ('confirmed', 'Confirmed'),
                          ('cancelled', 'Cancelled'),
                          ('rejected', 'Rejected'),
                        ])
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              label: Text(entry.$2),
                              selected: _filter == entry.$1,
                              onSelected: (_) => setState(() => _filter = entry.$1),
                              selectedColor: const Color(0xFF1A5276),
                              labelStyle: TextStyle(
                                color: _filter == entry.$1 ? Colors.white : Colors.black87,
                              ),
                              checkmarkColor: Colors.white,
                            ),
                          ),
                      ],
                    ),
                  ),

                  Expanded(
                    child: _filtered.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.inbox, size: 48, color: Colors.grey.shade300),
                                const SizedBox(height: 12),
                                Text(
                                  _filter == 'all' ? 'No bookings yet' : 'No $_filter bookings',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            itemCount: _filtered.length,
                            itemBuilder: (context, index) {
                              final booking = _filtered[index];
                              return _ManagerBookingCard(
                                booking: booking,
                                onTap: () async {
                                  await context.push(
                                    '/manager/booking',
                                    extra: booking,
                                  );
                                  _loadBookings();
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final int count;
  final Color color;
  final IconData icon;
  const _StatCard(this.label, this.count, this.color, this.icon);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 6),
            Text(
              '$count',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
            Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _ManagerBookingCard extends StatelessWidget {
  final Booking booking;
  final VoidCallback onTap;
  const _ManagerBookingCard({required this.booking, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: _statusColor(booking.status),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          booking.room?.name ?? 'Room',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                      ),
                      _StatusChip(booking.status),
                    ],
                  ),
                  const SizedBox(height: 6),
                  if (booking.userProfile != null)
                    Row(
                      children: [
                        Icon(Icons.person_outline, size: 14, color: Colors.grey.shade500),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${booking.userProfile!.fullName} · ${booking.userProfile!.email}',
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  if (booking.room != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      '${booking.room!.categoryLabel} · ${booking.room!.bedType}',
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                    ),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 13, color: Colors.grey),
                          const SizedBox(width: 4),
                          Text(
                            '${_fmt(booking.checkIn)} → ${_fmt(booking.checkOut)}',
                            style: const TextStyle(fontSize: 13),
                          ),
                        ],
                      ),
                      Text(
                        'Rs ${booking.totalPrice.toInt()}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A5276),
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                  if (booking.appliedDiscount != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.local_offer, size: 13, color: Colors.green),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            booking.appliedDiscount!,
                            style: const TextStyle(fontSize: 12, color: Colors.green, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (booking.paymentScreenshotUrl != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(Icons.receipt_long, size: 13, color: Colors.green.shade400),
                        const SizedBox(width: 4),
                        Text(
                          'Payment proof attached',
                          style: TextStyle(fontSize: 12, color: Colors.green.shade400),
                        ),
                      ],
                    ),
                  ],
                  if (booking.status == 'pending') ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Tap to review',
                          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                        ),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey.shade400),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _statusColor(String status) {
    return switch (status) {
      'confirmed' => Colors.green,
      'cancelled' || 'rejected' => Colors.red,
      _ => Colors.orange,
    };
  }

  String _fmt(DateTime d) => '${d.day}/${d.month}/${d.year}';
}

class _StatusChip extends StatelessWidget {
  final String status;
  const _StatusChip(this.status);

  @override
  Widget build(BuildContext context) {
    final (Color color, String label) = switch (status) {
      'confirmed' => (Colors.green, 'Confirmed'),
      'cancelled' => (Colors.red, 'Cancelled'),
      'rejected' => (Colors.red, 'Rejected'),
      _ => (Colors.orange, 'Pending'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}
