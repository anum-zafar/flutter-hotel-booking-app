import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/room.dart';
import '../../services/room_service.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../app_router.dart';

class RoomDetailScreen extends StatefulWidget {
  final String roomId;
  final DateTime? initialCheckIn;
  final DateTime? initialCheckOut;

  const RoomDetailScreen({
    super.key,
    required this.roomId,
    this.initialCheckIn,
    this.initialCheckOut,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  Room? _room;
  bool _loading = true;
  DateTime? _checkIn;
  DateTime? _checkOut;
  AvailabilityResult? _availability;
  bool _checkingAvailability = false;
  final _dateFmt = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    _checkIn = widget.initialCheckIn;
    _checkOut = widget.initialCheckOut;
    _loadRoom();
  }

  Future<void> _loadRoom() async {
    try {
      final room = await RoomService.fetchRoomById(widget.roomId);
      setState(() {
        _room = room;
        _loading = false;
      });
      if (_checkIn != null && _checkOut != null) _checkAvailability();
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  Future<void> _pickDates() async {
    final now = DateTime.now();
    final result = await showDateRangePicker(
      context: context,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      initialDateRange: _checkIn != null && _checkOut != null
          ? DateTimeRange(start: _checkIn!, end: _checkOut!)
          : null,
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF1A5276)),
        ),
        child: child!,
      ),
    );
    if (result == null) return;
    setState(() {
      _checkIn = result.start;
      _checkOut = result.end;
      _availability = null;
    });
    await _checkAvailability();
  }

  Future<void> _checkAvailability() async {
    if (_checkIn == null || _checkOut == null || _room == null) return;
    setState(() => _checkingAvailability = true);
    try {
      final result = await BookingService.getDetailedAvailability(
        roomId: _room!.id,
        checkIn: _checkIn!,
        checkOut: _checkOut!,
      );
      setState(() {
        _availability = result;
        _checkingAvailability = false;
      });
    } catch (e) {
      setState(() => _checkingAvailability = false);
    }
  }

  void _bookNow() {
    if (!AuthService.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please login to make a booking'),
          action: SnackBarAction(label: 'Login', onPressed: () => context.go('/login')),
        ),
      );
      return;
    }
    context.push(
      '/booking',
      extra: BookingArgs(room: _room!, checkIn: _checkIn!, checkOut: _checkOut!),
    );
  }

  int get _nights =>
      _checkIn != null && _checkOut != null ? _checkOut!.difference(_checkIn!).inDays : 0;

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_room == null) {
      return const Scaffold(body: Center(child: Text('Room not found')));
    }

    final room = _room!;
    final totalPrice = room.pricePerNight * _nights;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 240,
            pinned: true,
            backgroundColor: const Color(0xFF1A5276),
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    room.imagePath,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.6),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            shadows: [Shadow(blurRadius: 8, color: Colors.black45)],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: [
                            _ImageBadge(room.categoryLabel),
                            _ImageBadge(room.bedType),
                            _ImageBadge(room.locationLabel),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Price',
                              style: TextStyle(fontSize: 14, color: Colors.grey),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A5276),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Rs ${room.pricePerNight.toInt()} / night',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (room.description != null) ...[
                          const SizedBox(height: 14),
                          const Divider(),
                          const SizedBox(height: 8),
                          Text(
                            room.description!,
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  _SectionCard(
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
                              child: const Icon(Icons.calendar_month, color: Color(0xFF1A5276), size: 20),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              'Select Dates',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: _DateBox(
                                label: 'Check-In',
                                date: _checkIn,
                                format: _dateFmt,
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Icon(Icons.arrow_forward, size: 18, color: Colors.grey.shade400),
                            ),
                            Expanded(
                              child: _DateBox(
                                label: 'Check-Out',
                                date: _checkOut,
                                format: _dateFmt,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: _pickDates,
                            icon: const Icon(Icons.calendar_month, size: 18),
                            label: Text(_checkIn == null ? 'Pick Dates' : 'Change Dates'),
                          ),
                        ),
                      ],
                    ),
                  ),

                  if (_checkIn != null) ...[
                    const SizedBox(height: 14),
                    _SectionCard(
                      child: _checkingAvailability
                          ? const Row(
                              children: [
                                SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                ),
                                SizedBox(width: 12),
                                Text('Checking availability...'),
                              ],
                            )
                          : _buildAvailabilityWidget(),
                    ),
                  ],

                  if (_nights > 0 && (_availability?.isFullyAvailable ?? false)) ...[
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEBF5FB), Color(0xFFD6EAF8)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '$_nights night${_nights > 1 ? 's' : ''}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFF1A5276),
                                ),
                              ),
                              Text(
                                'Rs ${room.pricePerNight.toInt()} / night',
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                              ),
                            ],
                          ),
                          Text(
                            'Rs ${totalPrice.toInt()}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A5276),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: (_checkIn != null && _availability?.isFullyAvailable == true)
                          ? _bookNow
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: Text(
                        _checkIn == null ? 'Select Dates to Book' : 'Book Now',
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvailabilityWidget() {
    final result = _availability;
    if (result == null) return const SizedBox.shrink();

    if (result.isFullyAvailable) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.check_circle, color: Colors.green),
            SizedBox(width: 10),
            Text(
              'Available for your dates!',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
    }

    if (result.isFullyUnavailable) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel, color: Colors.red),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Fully booked for selected dates. Try different dates.',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.orange),
              SizedBox(width: 10),
              Text(
                'Not available for full stay',
                style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Available date ranges within your selection:',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 6),
        for (final range in result.availableRanges)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                const Icon(Icons.check, size: 16, color: Colors.green),
                const SizedBox(width: 6),
                Text(
                  range.label,
                  style: const TextStyle(fontSize: 13, color: Colors.green),
                ),
              ],
            ),
          ),
        const SizedBox(height: 10),
        Text(
          'Select one of the available ranges above to book.',
          style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}

class _ImageBadge extends StatelessWidget {
  final String label;
  const _ImageBadge(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  const _SectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _DateBox extends StatelessWidget {
  final String label;
  final DateTime? date;
  final DateFormat format;
  const _DateBox({required this.label, this.date, required this.format});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: date != null ? const Color(0xFFEBF5FB) : Colors.grey.shade50,
        border: Border.all(
          color: date != null ? const Color(0xFFD6EAF8) : Colors.grey.shade300,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
          const SizedBox(height: 4),
          Text(
            date != null ? format.format(date!) : '—',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: date != null ? const Color(0xFF1A5276) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }
}
