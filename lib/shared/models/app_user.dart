enum UserRole { parent, nurse, doctor }

class AppUser {
  final String uid;
  final String name;
  final String email;
  final UserRole role;
  final List<String> assignedPatients;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.assignedPatients = const [],
  });

  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: UserRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => UserRole.nurse,
      ),
      assignedPatients: List<String>.from(data['assignedPatients'] ?? []),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'email': email,
      'role': role.name,
      'assignedPatients': assignedPatients,
    };
  }
}
