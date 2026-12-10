class LoginResponse {
  final String refresh;
  final String access;
  final UserData userData;

  LoginResponse({required this.refresh, required this.access, required this.userData});

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      refresh: json['refresh'] ?? '',
      access: json['access'] ?? '',
      userData: UserData.fromJson(json['user_data'] ?? {}),
    );
  }
}

class UserData {
  final int id;
  final String firstName;
  final String lastName;
  final String? username;
  final String mobile;
  final String email;
  final String? avatar;
  final int? mypoints;
  /// Admin-approved account (booking & maintenance).
  final bool isVerified;
  final int nextServiceKm;
  final DateTime? nextServiceDate;
  /// [LoyaltyPoints.id] assigned in the admin dashboard.
  final int? userType;
  final int? loyaltyId;
  /// Tier label from backend: plus, premium, or elite.
  final String? loyaltyType;
  final int? pointsValueEgp;
  final int? spendLast12Months;
  final int? spendToNextTier;
  final String? nextTier;
  final int? pointsExpiringSoon;

  UserData({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.username,
    required this.mobile,
    required this.email,
    this.avatar,
    this.mypoints,
    this.isVerified = false,
    this.nextServiceKm = 0,
    this.nextServiceDate,
    this.userType,
    this.loyaltyId,
    this.loyaltyType,
    this.pointsValueEgp,
    this.spendLast12Months,
    this.spendToNextTier,
    this.nextTier,
    this.pointsExpiringSoon,
  });

  static DateTime? _parseDate(dynamic v) {
    if (v == null) return null;
    if (v is String && v.isNotEmpty) {
      return DateTime.tryParse(v.length >= 10 ? v.substring(0, 10) : v);
    }
    return null;
  }

  static int? _rewardInt(Map<String, dynamic> json, String key) {
    final rewards = json['rewards'];
    if (rewards is! Map) return null;
    final v = rewards[key];
    if (v is int) return v;
    return int.tryParse('${v ?? ''}');
  }

  static String? _optionalString(dynamic v) {
    if (v == null) return null;
    final s = v.toString().trim();
    return s.isEmpty ? null : s;
  }

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      id: json['id'] ?? 0,
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      username: json['username'],
      mobile: json['mobile'] ?? '',
      email: json['email'] ?? '',
      avatar: json['avatar'],
      mypoints: json['mypoints'] is int
          ? json['mypoints'] as int
          : int.tryParse('${json['mypoints'] ?? ''}'),
      isVerified: json['is_verified'] == true,
      nextServiceKm: json['next_service_km'] is int
          ? json['next_service_km'] as int
          : int.tryParse('${json['next_service_km'] ?? 0}') ?? 0,
      nextServiceDate: _parseDate(json['next_service_date']),
      userType: json['user_type'] is int
          ? json['user_type'] as int
          : int.tryParse('${json['user_type'] ?? ''}'),
      loyaltyId: json['loyalty_id'] is int
          ? json['loyalty_id'] as int
          : int.tryParse('${json['loyalty_id'] ?? ''}'),
      loyaltyType: _optionalString(json['loyalty_type']),
      pointsValueEgp: _rewardInt(json, 'points_value_egp'),
      spendLast12Months: _rewardInt(json, 'spend_last_12_months'),
      spendToNextTier: _rewardInt(json, 'spend_to_next_tier'),
      nextTier: json['rewards'] is Map
          ? _optionalString((json['rewards'] as Map)['next_tier'])
          : null,
      pointsExpiringSoon: _rewardInt(json, 'points_expiring_within_30_days'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'username': username,
    'mobile': mobile,
    'email': email,
    'avatar': avatar,
    'mypoints': mypoints,
    'is_verified': isVerified,
    'next_service_km': nextServiceKm,
    'next_service_date': nextServiceDate != null
        ? '${nextServiceDate!.year.toString().padLeft(4, '0')}-'
            '${nextServiceDate!.month.toString().padLeft(2, '0')}-'
            '${nextServiceDate!.day.toString().padLeft(2, '0')}'
        : null,
    'user_type': userType,
    'loyalty_id': loyaltyId,
    'loyalty_type': loyaltyType,
    'rewards': {
      'points_value_egp': pointsValueEgp,
      'spend_last_12_months': spendLast12Months,
      'spend_to_next_tier': spendToNextTier,
      'next_tier': nextTier,
      'points_expiring_within_30_days': pointsExpiringSoon,
    },
  };
}
