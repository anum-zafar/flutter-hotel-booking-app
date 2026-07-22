import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../models/room.dart';
import '../../models/discount.dart';
import '../../services/booking_service.dart';
import '../../services/storage_service.dart';
import '../../services/auth_service.dart';
import '../../services/admin_service.dart';

class BookingScreen extends StatefulWidget {
  final Room room;
  final DateTime checkIn;
  final DateTime checkOut;

  const BookingScreen({
    super.key,
    required this.room,
    required this.checkIn,
    required this.checkOut,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  Uint8List? _screenshotBytes;
  bool _loading = false;
  final _dateFmt = DateFormat('MMM d, y');

  List<Discount> _discounts = [];
  Discount? _selectedDiscount;

  // Replace with your actual payment account number
  static const _paymentAccount = 'JazzCash / EasyPaisa: 0300-0000000\n(Hotel Management)';

  int get _nights => widget.checkOut.difference(widget.checkIn).inDays;
  double get _basePrice => widget.room.pricePerNight * _nights;
  double get _discountAmount =>
      _selectedDiscount != null ? _basePrice * _selectedDiscount!.discountPercentage / 100 : 0;
  double get _totalPrice => _basePrice - _discountAmount;

  @override
  void initState() {
    super.initState();
    _loadDiscounts();
  }

  Future<void> _loadDiscounts() async {
    try {
      final all = await AdminService.getAllDiscounts();
      if (!mounted) return;
      setState(() {
        _discounts = all.where((d) => d.isCurrentlyValid).toList();
      });
    } catch (_) {}
  }

  Future<void> _pickScreenshot() async {
    final image = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    if (image == null) return;
    final bytes = await image.readAsBytes();
    setState(() => _screenshotBytes = bytes);
  }

  Future<void> _confirmBooking() async {
    if (_screenshotBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload your payment screenshot first')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final userId = AuthService.currentUser!.id;

      final bookingId = await BookingService.createBooking(
        roomId: widget.room.id,
        userId: userId,
        checkIn: widget.checkIn,
        checkOut: widget.checkOut,
        totalPrice: _totalPrice,
        appliedDiscount: _selectedDiscount != null
            ? '${_selectedDiscount!.title} (${_selectedDiscount!.discountPercentage}% off)'
            : null,
        originalPrice: _selectedDiscount != null ? _basePrice : null,
      );

      final url = await StorageService.uploadPaymentScreenshot(bookingId, _screenshotBytes!);
      await BookingService.updatePaymentScreenshot(bookingId, url);

      if (!mounted) return;
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle, color: Colors.green, size: 28),
              ),
              const SizedBox(width: 12),
              const Text('Booking Submitted!'),
            ],
          ),
          content: const Text(
            'Your booking is pending manager approval.\n\n'
            'You will be notified once your payment is verified.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                context.go('/home', extra: 1);
              },
              child: const Text('View My Bookings'),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceAll('Exception: ', '')),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Confirm Booking'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _card(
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
                        child: const Icon(Icons.summarize, color: Color(0xFF1A5276), size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Booking Summary',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  _row('Room', widget.room.name),
                  _row('Location', widget.room.locationLabel),
                  _row('Category', '${widget.room.categoryLabel} · ${widget.room.bedType}'),
                  _row('Check-In', _dateFmt.format(widget.checkIn)),
                  _row('Check-Out', _dateFmt.format(widget.checkOut)),
                  _row('Duration', '$_nights night${_nights > 1 ? 's' : ''}'),
                  const Divider(height: 24),
                  _row('Price/Night', 'Rs ${widget.room.pricePerNight.toInt()}'),
                  _row('Subtotal', 'Rs ${_basePrice.toInt()}'),
                  if (_selectedDiscount != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Discount (${_selectedDiscount!.discountPercentage}%)',
                            style: const TextStyle(color: Colors.green),
                          ),
                          Text(
                            '- Rs ${_discountAmount.toInt()}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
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
                        const Text(
                          'Total Amount',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                        ),
                        Text(
                          'Rs ${_totalPrice.toInt()}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Color(0xFF1A5276),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (_discounts.isNotEmpty) ...[
              const SizedBox(height: 14),
              _card(
                color: const Color(0xFFF0FFF4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E8449).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.local_offer, color: Color(0xFF1E8449), size: 20),
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Available Discounts',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap a discount to apply it',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _discounts.map((d) {
                        final selected = _selectedDiscount?.id == d.id;
                        return ChoiceChip(
                          label: Text('${d.title} (${d.discountPercentage}% off)'),
                          selected: selected,
                          onSelected: (_) {
                            setState(() {
                              _selectedDiscount = selected ? null : d;
                            });
                          },
                          selectedColor: const Color(0xFF1E8449),
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                          checkmarkColor: Colors.white,
                        );
                      }).toList(),
                    ),
                    if (_selectedDiscount?.description != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _selectedDiscount!.description!,
                        style: const TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ],
                ),
              ),
            ],

            const SizedBox(height: 14),

            _card(
              color: const Color(0xFFFEF9E7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.orange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.payment, color: Color(0xFFE67E22), size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Payment Instructions',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text('Transfer the total amount to:'),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: const Text(
                      _paymentAccount,
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'After payment, upload a screenshot below as proof.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            _card(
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
                        child: const Icon(Icons.camera_alt, color: Color(0xFF1A5276), size: 20),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Payment Screenshot',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Upload proof of your payment',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_screenshotBytes != null) ...[
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.memory(
                        _screenshotBytes!,
                        height: 180,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: _pickScreenshot,
                      icon: Icon(
                        _screenshotBytes == null ? Icons.upload : Icons.refresh,
                        size: 18,
                      ),
                      label: Text(
                        _screenshotBytes == null ? 'Upload Screenshot' : 'Change Screenshot',
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF5FB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD6EAF8)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 6),
                      const Text(
                        'Cancellation Policy',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('3+ days before check-in: 100% refund',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  const SizedBox(height: 2),
                  Text('2 days before: 50% refund',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                  const SizedBox(height: 2),
                  Text('1 day or less: No refund',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                ],
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _loading ? null : _confirmBooking,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Text('Confirm Booking'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child, Color? color}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color ?? Colors.white,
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

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600)),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w500),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
