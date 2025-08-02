class StorageKeys {
  // Private constructor to prevent instantiation
  StorageKeys._();
  
  // Todo related keys
  static const String todos = 'todos';
  static const String lastSync = 'last_sync';
  static const String userPreferences = 'user_preferences';
  static const String offlineMode = 'offline_mode';
  static const String pendingActions = 'pending_actions';
  
  // App settings
  static const String isDarkMode = 'is_dark_mode';
  static const String fontSize = 'font_size';
  static const String language = 'language';
  
  // Cache keys
  static const String cachedTodos = 'cached_todos';
  static const String cacheExpiry = 'cache_expiry';
}