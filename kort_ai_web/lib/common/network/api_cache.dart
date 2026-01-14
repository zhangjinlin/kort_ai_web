///接口缓存
class APICache {
  static final APICache _instance = APICache._internal();

  factory APICache() => _instance;

  APICache._internal();

  final Map<String, dynamic> _cache = {};

  void setCache(String key, dynamic value) {
    _cache[key] = value;
  }

  dynamic getCache(String key) {
    return _cache[key];
  }

  void clearCache() {
    _cache.clear();
  }
}
