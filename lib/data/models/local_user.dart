class LocalUser {
  final int? id;
  final String name;
  final String email;
  final DateTime createdAt;
  final String plan;
  final int aiUsed;
  final int aiLimit;
  final DateTime periodStart;

  const LocalUser({
    this.id,
    required this.name,
    required this.email,
    required this.createdAt,
    required this.plan,
    required this.aiUsed,
    required this.aiLimit,
    required this.periodStart,
  });

  LocalUser copyWith({
    int? id,
    String? name,
    String? email,
    DateTime? createdAt,
    String? plan,
    int? aiUsed,
    int? aiLimit,
    DateTime? periodStart,
  }) {
    return LocalUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
      plan: plan ?? this.plan,
      aiUsed: aiUsed ?? this.aiUsed,
      aiLimit: aiLimit ?? this.aiLimit,
      periodStart: periodStart ?? this.periodStart,
    );
  }

  bool get hasReachedLimit => aiUsed >= aiLimit;

  factory LocalUser.fromMap(Map<String, dynamic> map) {
    return LocalUser(
      id: map['id'] as int?,
      name: map['name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
      plan: map['plan'] as String? ?? 'free',
      aiUsed: map['aiUsed'] as int? ?? 0,
      aiLimit: map['aiLimit'] as int? ?? 20,
      periodStart: DateTime.tryParse(map['periodStart'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'createdAt': createdAt.toIso8601String(),
      'plan': plan,
      'aiUsed': aiUsed,
      'aiLimit': aiLimit,
      'periodStart': periodStart.toIso8601String(),
    };
  }
}
