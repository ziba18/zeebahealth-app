// Port of rn_legacy/types/database.ts (Profile) and AuthUser from rn_legacy/stores/authStore.ts.
// Both keep the raw JSON so the offline cache writes back exactly what the server sent.

class Profile {
  final Map<String, dynamic> json;
  const Profile(this.json);

  String get id => json['id'] as String? ?? '';
  String? get displayName => json['display_name'] as String?;
  String? get dateOfBirth => json['date_of_birth'] as String?;
  String? get avatarUrl => json['avatar_url'] as String?;
  int get averageCycleLength =>
      (json['average_cycle_length'] as num?)?.toInt() ?? 28;
  int get averagePeriodLength =>
      (json['average_period_length'] as num?)?.toInt() ?? 5;

  /// 'regular' | 'irregular' | 'unknown'
  String get cycleRegularity =>
      json['cycle_regularity'] as String? ?? 'unknown';
  bool get onboardingComplete => json['onboarding_complete'] == true;
  String get timezone => json['timezone'] as String? ?? 'UTC';
  bool get notificationsEnabled => json['notifications_enabled'] == true;
  bool get dailyLogReminderEnabled =>
      json['daily_log_reminder_enabled'] == true;

  /// 'HH:MM' (or 'HH:MM:SS' from the server).
  String get dailyLogReminderTime =>
      json['daily_log_reminder_time'] as String? ?? '20:00';
  String get createdAt => json['created_at'] as String? ?? '';
  String get updatedAt => json['updated_at'] as String? ?? '';

  /// A copy with some fields changed (keys in server snake_case).
  Profile merge(Map<String, dynamic> changes) => Profile({...json, ...changes});

  Map<String, dynamic> toJson() => json;
}

class AuthUser {
  final Map<String, dynamic> json;
  const AuthUser(this.json);

  String get id => json['id'] as String? ?? '';
  String get email => json['email'] as String? ?? '';
  bool get emailVerified => json['email_verified'] == true;

  /// The server wants the emailed code before anything else (password accounts, once email is set up).
  bool get verificationRequired => json['verification_required'] == true;

  /// Which consent wording she agreed to for storing health information; null = not asked yet.
  String? get healthConsentVersion => json['health_consent_version'] as String?;

  AuthUser merge(Map<String, dynamic> changes) =>
      AuthUser({...json, ...changes});

  Map<String, dynamic> toJson() => json;
}
