class UserInfo {
  final String email;
  final double transferEnable;
  final int? lastLoginAt; // 允许为 null
  final int createdAt;
  final bool banned; // 账户状态, true: 被封禁, false: 正常
  final bool remindExpire;
  final bool remindTraffic;
  final int? expiredAt; // 允许为 null
  final double balance; // 消费余额
  final double commissionBalance; // 剩余佣金余额
  final int planId;
  final double? discount; // 允许为 null
  final double? commissionRate; // 允许为 null
  final String? telegramId; // 允许为 null
  final String uuid;
  final String avatarUrl;

  UserInfo({
    required this.email,
    required this.transferEnable,
    this.lastLoginAt,
    required this.createdAt,
    required this.banned,
    required this.remindExpire,
    required this.remindTraffic,
    this.expiredAt,
    required this.balance,
    required this.commissionBalance,
    required this.planId,
    this.discount,
    this.commissionRate,
    this.telegramId,
    required this.uuid,
    required this.avatarUrl,
  });

  // 安全解析 int?，兼容 bool / num / String / null
  static int? _parseNullableInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is bool) return value ? 1 : 0;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }

  // 安全解析 int，默认 0
  static int _parseInt(dynamic value, {int fallback = 0}) {
    return _parseNullableInt(value) ?? fallback;
  }

  // 安全解析 bool，兼容 1/0、true/false、字符串
  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is num) return value != 0;
    if (value is String) {
      final lower = value.toLowerCase().trim();
      return lower == '1' || lower == 'true';
    }
    return false;
  }

  // 安全解析 double，默认 0.0
  static double _parseDouble(dynamic value, {double fallback = 0.0}) {
    if (value == null) return fallback;
    if (value is bool) return value ? 1.0 : 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? fallback;
    return fallback;
  }

  // 安全解析可空 double
  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is bool) return value ? 1.0 : 0.0;
    if (value is num) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // 安全解析 String
  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  // 从 JSON 创建 UserInfo 实例
  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      email: _parseString(json['email']),
      transferEnable: _parseDouble(json['transfer_enable']),
      lastLoginAt: _parseNullableInt(json['last_login_at']),
      createdAt: _parseInt(json['created_at']),
      banned: _parseBool(json['banned']),
      remindExpire: _parseBool(json['remind_expire']),
      remindTraffic: _parseBool(json['remind_traffic']),
      expiredAt: _parseNullableInt(json['expired_at']),
      balance: _parseDouble(json['balance']),
      commissionBalance: _parseDouble(json['commission_balance']),
      planId: _parseInt(json['plan_id']),
      discount: _parseNullableDouble(json['discount']),
      commissionRate: _parseNullableDouble(json['commission_rate']),
      telegramId: json['telegram_id']?.toString(),
      uuid: _parseString(json['uuid']),
      avatarUrl: _parseString(json['avatar_url']),
    );
  }
}
