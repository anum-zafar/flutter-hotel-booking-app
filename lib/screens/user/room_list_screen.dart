import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../models/room.dart';
import '../../services/room_service.dart';
import '../../services/booking_service.dart';

class RoomListScreen extends StatefulWidget {
  final String location;
  const RoomListScreen({super.key, required this.location});

  @override
  State<RoomListScreen> createState() => _RoomListScreenState();
}

class _RoomListScreenState extends State<RoomListScreen> {
  List<Room> _rooms = [];
  Set<String> _bookedRoomIds = {};
  bool _loading = true;
  String _selectedCategory = 'all';
  DateTime? _checkIn;
  DateTime? _checkOut;
  final _dateFmt = DateFormat('MMM d, y');

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    setState(() => _loading = true);
    try {
      final rooms = await RoomService.fetchRoomsByLocation(widget.location);
      setState(() {
        _rooms = rooms;
        _loading = false;
      });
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
      _bookedRoomIds = {};
    });
    final booked = await BookingService.getBookedRoomIds(
      checkIn: _checkIn!,
      checkOut: _checkOut!,
    );
    setState(() => _bookedRoomIds = booked);
  }

  void _clearDates() {
    setState(() {
      _checkIn = null;
      _checkOut = null;
      _bookedRoomIds = {};
    });
  }

  List<Room> get _filteredRooms {
    if (_selectedCategory == 'all') return _rooms;
    return _rooms.where((r) => r.category == _selectedCategory).toList();
  }

  @override
  Widget build(BuildContext context) {
    final locationLabel = widget.location == 'kaghan' ? 'Kaghan' : 'Shogran';

    return Scaffold(
      appBar: AppBar(
        title: Text('$locationLabel Rooms'),
      ),
      body: Column(
        children: [
          InkWell(
            onTap: _pickDates,
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFD6EAF8)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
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
                  Expanded(
                    child: Text(
                      _checkIn == null
                          ? 'Select check-in / check-out dates'
                          : '${_dateFmt.format(_checkIn!)}  →  ${_dateFmt.format(_checkOut!)}',
                      style: TextStyle(
                        color: _checkIn == null ? Colors.grey.shade500 : const Color(0xFF1A5276),
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (_checkIn != null)
                    GestureDetector(
                      onTap: _clearDates,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.grey, size: 16),
                      ),
                    ),
                ],
              ),
            ),
          ),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                for (final entry in [
                  ('all', 'All Rooms'),
                  ('basic', 'Basic'),
                  ('vip', 'VIP'),
                  ('deluxe', 'Deluxe'),
                ])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(entry.$2),
                      selected: _selectedCategory == entry.$1,
                      onSelected: (_) => setState(() => _selectedCategory = entry.$1),
                      selectedColor: const Color(0xFF1A5276),
                      labelStyle: TextStyle(
                        color: _selectedCategory == entry.$1 ? Colors.white : Colors.black87,
                      ),
                      checkmarkColor: Colors.white,
                    ),
                  ),
              ],
            ),
          ),

          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filteredRooms.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.hotel, size: 56, color: Colors.grey.shade300),
                            const SizedBox(height: 12),
                            const Text(
                              'No rooms found',
                              style: TextStyle(color: Colors.grey, fontSize: 15),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                        itemCount: _filteredRooms.length,
                        itemBuilder: (context, index) {
                          final room = _filteredRooms[index];
                          final isBooked = _bookedRoomIds.contains(room.id);
                          return _RoomCard(
                            room: room,
                            isBooked: isBooked,
                            datesSelected: _checkIn != null,
                            onTap: () => context.push('/room/${room.id}', extra: {
                              'checkIn': _checkIn,
                              'checkOut': _checkOut,
                            }),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}

class _RoomCard extends StatelessWidget {
  final Room room;
  final bool isBooked;
  final bool datesSelected;
  final VoidCallback onTap;

  const _RoomCard({
    required this.room,
    required this.isBooked,
    required this.datesSelected,
    required this.onTap,
  });

  Color get _categoryColor {
    switch (room.category) {
      case 'vip':
        return Colors.purple;
      case 'deluxe':
        return Colors.amber.shade700;
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  room.imagePath,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      room.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        _Badge(room.categoryLabel, _categoryColor),
                        const SizedBox(width: 6),
                        _Badge(room.bedType, Colors.blueGrey),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Rs ${room.pricePerNight.toInt()} / night',
                      style: const TextStyle(
                        color: Color(0xFF1A5276),
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              if (datesSelected)
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isBooked
                        ? Colors.orange.withValues(alpha: 0.1)
                        : Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isBooked ? Icons.event_busy : Icons.check_circle,
                    color: isBooked ? Colors.orange : Colors.green,
                    size: 22,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
