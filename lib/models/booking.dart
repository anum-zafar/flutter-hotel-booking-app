import 'room.dart';
import 'user_profile.dart';

class Booking {
  final String id;
  final String roomId;
  final String userId;
  final DateTime checkIn;
  final DateTime checkOut;
  final String status; // 'pending' | 'confirmed' | 'cancelled' | 'rejected'
  final double totalPrice;
  final String? paymentScreenshotUrl;
  final int? refundPercentage;
  final String? cancellationReason;
  final String? appliedDiscount; // e.g. "Summer Sale (20% off)"
  final double? originalPrice; // price before discount
  final DateTime createdAt;

  final Room? room;
  final UserProfile? userProfile;

  const Booking({
    required this.id,
    required this.roomId,
    required this.userId,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.totalPrice,
    required this.createdAt,
    this.paymentScreenshotUrl,
    this.refundPercentage,
    this.cancellationReason,
    this.appliedDiscount,
    this.originalPrice,
    this.room,
    this.userProfile,
  });

  factory Booking.fromMap(Map<String, dynamic> map) {
    return Booking(
      id: map['id'] as String,
      roomId: map['room_id'] as String,
      userId: map['user_id'] as String,
      checkIn: DateTime.parse(map['check_in'] as String),
      checkOut: DateTime.parse(map['check_out'] as String),
      status: map['status'] as String,
      totalPrice: (map['total_price'] as num).toDouble(),
      paymentScreenshotUrl: map['payment_screenshot_url'] as String?,
      refundPercentage: map['refund_percentage'] as int?,
      cancellationReason: map['cancellation_reason'] as String?,
      appliedDiscount: map['applied_discount'] as String?,
      originalPrice: map['original_price'] != null
          ? (map['original_price'] as num).toDouble()
          : null,
      createdAt: DateTime.parse(map['created_at'] as String),
      room: map['rooms'] != null
          ? Room.fromMap(map['rooms'] as Map<String, dynamic>)
          : null,
      userProfile: map['profiles'] != null
          ? UserProfile.fromMap(map['profiles'] as Map<String, dynamic>)
          : null,
    );
  }

  int get nights => checkOut.difference(checkIn).inDays;

  /// Returns refund % based on cancellation policy:
  /// 3+ days before check-in → 100%
  /// 2 days before → 50%
  /// 1 day or less → 0%
  static int calculateRefund(DateTime checkIn) {
    final daysUntilCheckIn = checkIn.difference(DateTime.now()).inDays;
    if (daysUntilCheckIn >= 3) return 100;
    if (daysUntilCheckIn == 2) return 50;
    return 0;
  }
}
