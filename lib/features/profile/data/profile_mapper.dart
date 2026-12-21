import '../domain/entities/user_profile.dart';

abstract final class ProfileMapper {
  static UserProfile fromRow(Map<String, dynamic> r, {String? uid}) => UserProfile(
        uid: uid ?? r['id'] as String,
        email: r['email'] as String? ?? '',
        displayName: (r['display_name'] ?? r['displayName']) as String? ?? '',
        avatar: r['avatar'] as String? ?? UserProfile.defaultAvatar,
        dailyGoal: ((r['daily_goal'] ?? r['dailyGoal']) as num?)?.toInt() ?? UserProfile.defaultDailyGoal,
        level: LearnerLevel.values.asNameMap()[r['level']] ?? UserProfile.defaultLevel,
        photoPath: r['photo_path'] as String?,
        createdAt: _date(r['created_at'] ?? r['createdAt']),
      );

  static Map<String, dynamic> toRow(UserProfile p) => {
        'email': p.email,
        'display_name': p.displayName,
        'avatar': p.avatar,
        'daily_goal': p.dailyGoal,
        'level': p.level.name,
        'photo_path': p.photoPath,
      };

  static DateTime? _date(Object? v) => v is String ? DateTime.tryParse(v)?.toLocal() : null;
}
