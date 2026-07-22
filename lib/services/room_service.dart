import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/room.dart';

class RoomService {
  static final _client = Supabase.instance.client;

  static Future<List<Room>> fetchRoomsByLocation(String location) async {
    final response = await _client
        .from('rooms')
        .select()
        .eq('location', location)
        .eq('is_active', true)
        .order('category')
        .order('bed_type');
    return (response as List).map((r) => Room.fromMap(r)).toList();
  }

  static Future<Room> fetchRoomById(String id) async {
    final response = await _client
        .from('rooms')
        .select()
        .eq('id', id)
        .single();
    return Room.fromMap(response);
  }
}
