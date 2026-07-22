import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/booking.dart';

class AvailableDateRange {
  final DateTime start;
  final DateTime end;
  const AvailableDateRange({required this.start, required this.end});

  int get nights => end.difference(start).inDays;

  String get label {
    final fmt = DateFormat('MMM d');
    return '${fmt.format(start)} – ${fmt.format(end)} ($nights night${nights > 1 ? 's' : ''})';
  }
}

class AvailabilityResult {
  final bool isFullyAvailable;
  final List<AvailableDateRange> availableRanges;

  const AvailabilityResult({
    required this.isFullyAvailable,
    this.availableRanges = const [],
  });

  bool get hasPartialAvailability => !isFullyAvailable && availableRanges.isNotEmpty;
  bool get isFullyUnavailable => !isFullyAvailable && availableRanges.isEmpty;
}

class BookingService {
  static final _client = Supabase.instance.client;
  static final _dateFmt = DateFormat('yyyy-MM-dd');

  /// Returns IDs of rooms that have ANY booking overlapping the date range.
  /// Uses a SECURITY DEFINER function to bypass RLS for availability checks.
  static Future<Set<String>> getBookedRoomIds({
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    final response = await _client.rpc('get_booked_room_ids', params: {
      'p_check_in': _dateFmt.format(checkIn),
      'p_check_out': _dateFmt.format(checkOut),
    });

    return Set<String>.from(
      (response as List).map((id) => id as String),
    );
  }

  /// Detailed availability for a single room — used in room detail screen.
  /// Uses a SECURITY DEFINER function to bypass RLS for availability checks.
  static Future<AvailabilityResult> getDetailedAvailability({
    required String roomId,
    required DateTime checkIn,
    required DateTime checkOut,
  }) async {
    final response = await _client.rpc('get_room_bookings', params: {
      'p_room_id': roomId,
      'p_check_in': _dateFmt.format(checkIn),
      'p_check_out': _dateFmt.format(checkOut),
    });

    if ((response as List).isEmpty) {
      return const AvailabilityResult(isFullyAvailable: true);
    }

    final bookedRanges = response
        .map((b) => (
              start: DateTime.parse(b['check_in'] as String),
              end: DateTime.parse(b['check_out'] as String),
            ))
        .toList();

    final freeRanges = _findFreeRanges(checkIn, checkOut, bookedRanges);
    return AvailabilityResult(isFullyAvailable: false, availableRanges: freeRanges);
  }

  static List<AvailableDateRange> _findFreeRanges(
    DateTime start,
    DateTime end,
    List<({DateTime start, DateTime end})> bookedRanges,
  ) {
    final free = <AvailableDateRange>[];
    var cursor = start;

    final sorted = [...bookedRanges]..sort((a, b) => a.start.compareTo(b.start));

    for (final booked in sorted) {
      final clippedStart = booked.start.isBefore(start) ? start : booked.start;
      final clippedEnd = booked.end.isAfter(end) ? end : booked.end;

      if (cursor.isBefore(clippedStart)) {
        free.add(AvailableDateRange(start: cursor, end: clippedStart));
      }
      if (clippedEnd.isAfter(cursor)) cursor = clippedEnd;
    }

    if (cursor.isBefore(end)) {
      free.add(AvailableDateRange(start: cursor, end: end));
    }

    return free.where((r) => r.nights >= 1).toList();
  }

  static Future<String> createBooking({
    required String roomId,
    required String userId,
    required DateTime checkIn,
    required DateTime checkOut,
    required double totalPrice,
    String? appliedDiscount,
    double? originalPrice,
  }) async {
    final data = <String, dynamic>{
      'room_id': roomId,
      'user_id': userId,
      'check_in': _dateFmt.format(checkIn),
      'check_out': _dateFmt.format(checkOut),
      'total_price': totalPrice,
      'status': 'pending',
    };
    if (appliedDiscount != null) {
      data['applied_discount'] = appliedDiscount;
      data['original_price'] = originalPrice;
    }
    final response = await _client
        .from('bookings')
        .insert(data)
        .select('id')
        .single();
    return response['id'] as String;
  }

  static Future<void> updatePaymentScreenshot(String bookingId, String url) async {
    await _client
        .from('bookings')
        .update({'payment_screenshot_url': url})
        .eq('id', bookingId);
  }

  static Future<List<Booking>> getUserBookings(String userId) async {
    final response = await _client
        .from('bookings')
        .select('*, rooms(*)')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (response as List).map((b) => Booking.fromMap(b)).toList();
  }

  static Future<void> cancelBooking(String bookingId, DateTime checkIn) async {
    final refund = Booking.calculateRefund(checkIn);
    await _client.from('bookings').update({
      'status': 'cancelled',
      'refund_percentage': refund,
    }).eq('id', bookingId);
  }

  /// Manager: fetch all bookings for their branch (RLS filters automatically by branch).
  static Future<List<Booking>> getManagerBookings() async {
    final response = await _client
        .from('bookings')
        .select('*, rooms(*), profiles(*)')
        .order('created_at', ascending: false);
    return (response as List).map((b) => Booking.fromMap(b)).toList();
  }

  /// Manager/Admin: confirm or reject a booking.
  static Future<void> updateBookingStatus(String bookingId, String status) async {
    await _client
        .from('bookings')
        .update({'status': status})
        .eq('id', bookingId);
  }

  /// Admin: fetch ALL bookings across all branches.
  static Future<List<Booking>> getAllBookings() async {
    final response = await _client
        .from('bookings')
        .select('*, rooms(*), profiles(*)')
        .order('created_at', ascending: false);
    return (response as List).map((b) => Booking.fromMap(b)).toList();
  }
}
