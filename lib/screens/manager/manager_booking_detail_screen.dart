import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/booking.dart';
import '../../services/booking_service.dart';

class ManagerBookingDetailScreen extends StatefulWidget {
  final Booking booking;
  const ManagerBookingDetailScreen({super.key, required this.booking});

  @override
  State<ManagerBookingDetailScreen> createState() => _ManagerBookingDetailScreenState();
}

class _ManagerBookingDetailScreenState extends State<ManagerBookingDetailScreen> {
  bool _loading = false;
  late Booking _booking;
  final _dateFmt = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    _booking = widget.booking;
  }

  Future<void> _updateStatus(String status) async {
    final action = status == 'confirmed' ? 'Confirm' : 'Reject';
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('$action Booking?'),
        content: Text(
          status == 'confirmed'
              ? 'This will confirm the booking and notify the guest.'
              : 'This will reject the booking. The guest will be notified.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'confirmed' ? Colors.green : Colors.red,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() => _loading = true);
    try {
      await BookingService.updateBookingStatus(_booking.id, status);
      setState(() {
        _booking = Booking(
          id: _booking.id,
          roomId: _booking.roomId,
          userId: _booking.userId,
          checkIn: _booking.checkIn,
          checkOut: _booking.checkOut,
          status: status,
          totalPrice: _booking.totalPrice,
          createdAt: _booking.createdAt,
          paymentScreenshotUrl: _booking.paymentScreenshotUrl,
          refundPercentage: _booking.refundPercentage,
          appliedDiscount: _booking.appliedDiscount,
          originalPrice: _booking.originalPrice,
          room: _booking.room,
          userProfile: _booking.userProfile,
        );
        _loading = false;
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Booking ${status == 'confirmed' ? 'confirmed' : 'rejected'} successfully'),
          backgroundColor: status == 'confirmed' ? Colors.green : Colors.red,
        ),
      );
      context.pop();
    } catch (e) {
      setState(() => _loading = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final room = _booking.room;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _statusColor(_booking.status).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _statusColor(_booking.status).withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _statusColor(_booking.status).withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_statusIcon(_booking.status), color: _statusColor(_booking.status), size: 22),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Status', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Text(
                        _booking.status.toUpperCase(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: _statusColor(_booking.status),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (_booking.userProfile != null)
              _section(
                icon: Icons.person_outline,
                title: 'Guest Information',
                child: Column(
                  children: [
                    _row('Name', _booking.userProfile!.fullName),
                    _row('Email', _booking.userProfile!.email),
                  ],
                ),
              ),

            if (_booking.userProfile != null) const SizedBox(height: 14),

            _section(
              icon: Icons.info_outline,
              title: 'Booking Information',
              child: Column(
                children: [
                  if (room != null) ...[
                    _row('Room', room.name),
                    _row('Location', room.locationLabel),
                    _row('Category', '${room.categoryLabel} · ${room.bedType}'),
                    _row('Price/Night', 'Rs ${room.pricePerNight.toInt()}'),
                    const Divider(height: 20),
                  ],
                  _row('Check-In', _dateFmt.format(_booking.checkIn)),
                  _row('Check-Out', _dateFmt.format(_booking.checkOut)),
                  _row('Nights', '${_booking.nights} night${_booking.nights > 1 ? 's' : ''}'),
                  if (_booking.appliedDiscount != null) ...[
                    const Divider(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      decoration: BoxDecoration(
                        color: Colors.green.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.green.withValues(alpha: 0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.local_offer, size: 18, color: Colors.green),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _booking.appliedDiscount!,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Colors.green,
                                    fontSize: 13,
                                  ),
                                ),
                                if (_booking.originalPrice != null)
                                  Text(
                                    'Original: Rs ${_booking.originalPrice!.toInt()} → Paid: Rs ${_booking.totalPrice.toInt()}',
                                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Divider(height: 20),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF5FB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                        Text(
                          'Rs ${_booking.totalPrice.toInt()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: Color(0xFF1A5276),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            _section(
              icon: Icons.receipt_long,
              title: 'Payment Screenshot',
              child: _booking.paymentScreenshotUrl != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest payment proof:',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            _booking.paymentScreenshotUrl!,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, progress) {
                              if (progress == null) return child;
                              return const SizedBox(
                                height: 120,
                                child: Center(child: CircularProgressIndicator()),
                              );
                            },
                            errorBuilder: (context, error, stack) => Container(
                              height: 100,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Center(
                                child: Text('Could not load image', style: TextStyle(color: Colors.grey)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'No payment screenshot uploaded yet',
                            style: TextStyle(color: Colors.orange),
                          ),
                        ],
                      ),
                    ),
            ),

            const SizedBox(height: 20),

            if (_booking.status == 'pending') ...[
              if (_loading)
                const Center(child: CircularProgressIndicator())
              else
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _updateStatus('rejected'),
                        icon: const Icon(Icons.close),
                        label: const Text('Reject'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _updateStatus('confirmed'),
                        icon: const Icon(Icons.check),
                        label: const Text('Confirm'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
            ],
          ],
        ),
      ),
    );
  }

  Widget _section({required IconData icon, required String title, required Widget child}) {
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
                child: Icon(icon, size: 18, color: const Color(0xFF1A5276)),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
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

  IconData _statusIcon(String status) {
    return switch (status) {
      'confirmed' => Icons.check_circle,
      'cancelled' || 'rejected' => Icons.cancel,
      _ => Icons.hourglass_top,
    };
  }
}
