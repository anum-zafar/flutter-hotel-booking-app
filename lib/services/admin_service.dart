import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user_profile.dart';
import '../models/discount.dart';

class AdminService {
  static final _client = Supabase.instance.client;
  static final _dateFmt = DateFormat('yyyy-MM-dd');

  static Future<List<UserProfile>> getAllProfiles() async {
    final response = await _client
        .from('profiles')
        .select()
        .order('created_at');
    return (response as List).map((p) => UserProfile.fromMap(p)).toList();
  }

  static Future<void> updateUserRole({
    required String userId,
    required String role,
    String? branch,
  }) async {
    await _client.from('profiles').update({
      'role': role,
      'branch': branch,
    }).eq('id', userId);
  }

  static Future<List<Discount>> getAllDiscounts() async {
    final response = await _client
        .from('discounts')
        .select()
        .order('created_at', ascending: false);
    return (response as List).map((d) => Discount.fromMap(d)).toList();
  }

  static Future<void> createDiscount({
    required String title,
    String? description,
    required int discountPercentage,
    required DateTime validFrom,
    required DateTime validUntil,
  }) async {
    await _client.from('discounts').insert({
      'title': title,
      'description': description,
      'discount_percentage': discountPercentage,
      'valid_from': _dateFmt.format(validFrom),
      'valid_until': _dateFmt.format(validUntil),
      'is_active': true,
    });
  }

  static Future<void> toggleDiscount(String id, bool isActive) async {
    await _client.from('discounts').update({'is_active': isActive}).eq('id', id);
  }

  static Future<void> deleteDiscount(String id) async {
    await _client.from('discounts').delete().eq('id', id);
  }
}
