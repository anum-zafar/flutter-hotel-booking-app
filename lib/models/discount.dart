class Discount {
  final String id;
  final String title;
  final String? description;
  final int discountPercentage;
  final DateTime validFrom;
  final DateTime validUntil;
  final bool isActive;

  const Discount({
    required this.id,
    required this.title,
    required this.discountPercentage,
    required this.validFrom,
    required this.validUntil,
    this.description,
    this.isActive = true,
  });

  factory Discount.fromMap(Map<String, dynamic> map) {
    return Discount(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String?,
      discountPercentage: map['discount_percentage'] as int,
      validFrom: DateTime.parse(map['valid_from'] as String),
      validUntil: DateTime.parse(map['valid_until'] as String),
      isActive: map['is_active'] as bool? ?? true,
    );
  }

  bool get isCurrentlyValid {
    final now = DateTime.now();
    return isActive && now.isAfter(validFrom) && now.isBefore(validUntil);
  }
}
