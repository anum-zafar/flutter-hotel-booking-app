class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String role; // 'user', 'manager', 'admin'
  final String? branch; // 'kaghan', 'shogran' — only for managers

  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    this.branch,
  });

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: map['id'] as String,
      email: map['email'] as String,
      fullName: map['full_name'] as String,
      role: map['role'] as String,
      branch: map['branch'] as String?,
    );
  }
}


