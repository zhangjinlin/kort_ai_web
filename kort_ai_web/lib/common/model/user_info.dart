class UserInfo {
  /// 写个单例
  static final UserInfo _instance = UserInfo._internal();

  factory UserInfo() => _instance;

  UserInfo._internal();

  String token = "";
}
