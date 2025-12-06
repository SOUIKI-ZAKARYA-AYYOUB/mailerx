import 'package:equatable/equatable.dart';

class LocalUser extends Equatable {
  final int? id;
  final String name;
  final String email;
  final String plan;
  final int aiUsed;
  final int aiLimit;
  final int translationUsed;
  final int translationLimit;
  final int replyUsed;
  final int replyLimit;
  final int summaryUsed;
  final int summaryLimit;
  final DateTime createdAt;
  final DateTime periodStart;

  const LocalUser({
    this.id,
    required this.name,
    required this.email,
    required this.plan,
    required this.aiUsed,
    required this.aiLimit,
    required this.translationUsed,
    required this.translationLimit,
    required this.replyUsed,
    required this.replyLimit,
    required this.summaryUsed,
    required this.summaryLimit,
    required this.createdAt,
    required this.periodStart,
  });

  LocalUser copyWith({
    int? id,
    String? name,
    String? email,
    String? plan,
    int? aiUsed,
    int? aiLimit,
    int? translationUsed,
    int? translationLimit,
    int? replyUsed,
    int? replyLimit,
    int? summaryUsed,
    int? summaryLimit,
    DateTime? createdAt,
    DateTime? periodStart,
  }) {
    return LocalUser(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      plan: plan ?? this.plan,
      aiUsed: aiUsed ?? this.aiUsed,
      aiLimit: aiLimit ?? this.aiLimit,
      translationUsed: translationUsed ?? this.translationUsed,
      translationLimit: translationLimit ?? this.translationLimit,
      replyUsed: replyUsed ?? this.replyUsed,
      replyLimit: replyLimit ?? this.replyLimit,
      summaryUsed: summaryUsed ?? this.summaryUsed,
      summaryLimit: summaryLimit ?? this.summaryLimit,
      createdAt: createdAt ?? this.createdAt,
      periodStart: periodStart ?? this.periodStart,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'plan': plan,
      'aiUsed': aiUsed,
      'aiLimit': aiLimit,
      'translationUsed': translationUsed,
      'translationLimit': translationLimit,
      'replyUsed': replyUsed,
      'replyLimit': replyLimit,
      'summaryUsed': summaryUsed,
      'summaryLimit': summaryLimit,
      'createdAt': createdAt.toIso8601String(),
      'periodStart': periodStart.toIso8601String(),
    };
  }

  factory LocalUser.fromMap(Map<String, dynamic> map) {
    return LocalUser(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      plan: map['plan'] as String,
      aiUsed: map['aiUsed'] as int,
      aiLimit: map['aiLimit'] as int,
      translationUsed: map['translationUsed'] as int,
      translationLimit: map['translationLimit'] as int,
      replyUsed: map['replyUsed'] as int,
      replyLimit: map['replyLimit'] as int,
      summaryUsed: map['summaryUsed'] as int,
      summaryLimit: map['summaryLimit'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
      periodStart: DateTime.parse(map['periodStart'] as String),
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        email,
        plan,
        aiUsed,
        aiLimit,
        translationUsed,
        translationLimit,
        replyUsed,
        replyLimit,
        summaryUsed,
        summaryLimit,
        createdAt,
        periodStart
      ];
}
