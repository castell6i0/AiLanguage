import 'package:flutter/foundation.dart';

import '../../../auth/domain/entities/app_user.dart';

enum LearnerLevel { beginner, intermediate, advanced }

@immutable
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    required this.displayName,
    this.avatar = defaultAvatar,
    this.dailyGoal = defaultDailyGoal,
    this.level = defaultLevel,
    this.photoPath,
    this.createdAt,
  });

  factory UserProfile.initial(AppUser user) => UserProfile(
        uid: user.uid,
        email: user.email,
        displayName: user.displayName?.trim().isNotEmpty == true
            ? user.displayName!.trim()
            : user.email.split('@').first,
        createdAt: DateTime.now(),
      );

  static const defaultAvatar = 'lavender';
  static const defaultDailyGoal = 10;
  static const defaultLevel = LearnerLevel.beginner;
  static const minDailyGoal = 1;
  static const maxDailyGoal = 50;

  final String uid;
  final String email;
  final String displayName;
  final String avatar;
  final int dailyGoal;
  final LearnerLevel level;
  final String? photoPath;
  final DateTime? createdAt;

  bool get hasPhoto => photoPath != null;

  UserProfile copyWith({String? displayName, String? avatar, int? dailyGoal, LearnerLevel? level}) => UserProfile(
        uid: uid,
        email: email,
        displayName: displayName ?? this.displayName,
        avatar: avatar ?? this.avatar,
        dailyGoal: dailyGoal ?? this.dailyGoal,
        level: level ?? this.level,
        photoPath: photoPath,
        createdAt: createdAt,
      );

  UserProfile withPhoto(String? path) => UserProfile(
        uid: uid,
        email: email,
        displayName: displayName,
        avatar: avatar,
        dailyGoal: dailyGoal,
        level: level,
        photoPath: path,
        createdAt: createdAt,
      );

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName &&
      other.avatar == avatar &&
      other.dailyGoal == dailyGoal &&
      other.level == level &&
      other.photoPath == photoPath &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(uid, email, displayName, avatar, dailyGoal, level, photoPath, createdAt);
}
