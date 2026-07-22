import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';

class StorageService {
  static final _client = Supabase.instance.client;
  static const _bucket = 'payment-screenshots';

  static Future<String> uploadPaymentScreenshot(
    String bookingId,
    Uint8List bytes,
  ) async {
    final path = 'booking_$bookingId.jpg';
    await _client.storage.from(_bucket).uploadBinary(
      path,
      bytes,
      fileOptions: const FileOptions(contentType: 'image/jpeg'),
    );
    return _client.storage.from(_bucket).getPublicUrl(path);
  }
}
