class Room {
  final String id;
  final String name;
  final String location; // 'kaghan' | 'shogran'
  final String category; // 'basic' | 'vip' | 'deluxe'
  final String bedType; // '1-bed' | '2-bed'
  final double pricePerNight;
  final String? description;
  final String? imageUrl;
  final bool isActive;

  const Room({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.bedType,
    required this.pricePerNight,
    this.description,
    this.imageUrl,
    this.isActive = true,
  });

  factory Room.fromMap(Map<String, dynamic> map) {
    return Room(
      id: map['id'] as String,
      name: map['name'] as String,
      location: map['location'] as String,
      category: map['category'] as String,
      bedType: map['bed_type'] as String,
      pricePerNight: (map['price_per_night'] as num).toDouble(),
      description: map['description'] as String?,
      imageUrl: map['image_url'] as String?,
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  String get categoryLabel {
    switch (category) {
      case 'vip':
        return 'VIP';
      case 'deluxe':
        return 'Deluxe';
      default:
        return 'Basic';
    }
  }

  String get locationLabel {
    return location == 'kaghan' ? 'Kaghan' : 'Shogran';
  }

  /// Alternates between two images per category based on room ID.
  String get imagePath {
    final useAlt = id.hashCode % 2 == 1;
    if (!useAlt) return 'assets/images/$category.jpg';
    switch (category) {
      case 'vip':
        return 'assets/images/vip1.avif';
      case 'deluxe':
        return 'assets/images/deluxe1.jpg';
      default:
        return 'assets/images/basic1.jpg';
    }
  }
}
