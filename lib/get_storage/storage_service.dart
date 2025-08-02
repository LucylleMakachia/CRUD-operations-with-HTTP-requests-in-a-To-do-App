import 'package:get_storage/get_storage.dart';
import '../models/todo_model.dart';
import 'storage_keys.dart';

class StorageService {
  static final GetStorage _box = GetStorage();
  
  // Initialize storage
  static Future<void> init() async {
    await GetStorage.init();
  }
  
  // Todo Operations
  static void saveTodos(List<Todo> todos) {
    final todosJson = todos.map((todo) => todo.toJson()).toList();
    _box.write(StorageKeys.todos, todosJson);
    _box.write(StorageKeys.lastSync, DateTime.now().toIso8601String());
  }
  
  static List<Todo> getTodos() {
    final todosJson = _box.read<List>(StorageKeys.todos);
    if (todosJson == null) return [];
    
    return todosJson
        .map((json) => Todo.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
  
  static void saveTodo(Todo todo) {
    final todos = getTodos();
    final index = todos.indexWhere((t) => t.id == todo.id);
    
    if (index != -1) {
      todos[index] = todo;
    } else {
      todos.add(todo);
    }
    
    saveTodos(todos);
  }
  
  static void deleteTodo(int todoId) {
    final todos = getTodos();
    todos.removeWhere((todo) => todo.id == todoId);
    saveTodos(todos);
  }
  
  // Cache Operations
  static void cacheTodos(List<Todo> todos) {
    final todosJson = todos.map((todo) => todo.toJson()).toList();
    _box.write(StorageKeys.cachedTodos, todosJson);
    _box.write(StorageKeys.cacheExpiry, DateTime.now().add(const Duration(hours: 1)).toIso8601String());
  }
  
  static List<Todo>? getCachedTodos() {
    final expiryString = _box.read<String>(StorageKeys.cacheExpiry);
    if (expiryString == null) return null;
    
    final expiry = DateTime.parse(expiryString);
    if (DateTime.now().isAfter(expiry)) {
      clearCache();
      return null;
    }
    
    final todosJson = _box.read<List>(StorageKeys.cachedTodos);
    if (todosJson == null) return null;
    
    return todosJson
        .map((json) => Todo.fromJson(Map<String, dynamic>.from(json)))
        .toList();
  }
  
  static void clearCache() {
    _box.remove(StorageKeys.cachedTodos);
    _box.remove(StorageKeys.cacheExpiry);
  }
  
  // Offline Operations
  static void saveOfflineAction(Map<String, dynamic> action) {
    final actions = getOfflineActions();
    actions.add(action);
    _box.write(StorageKeys.pendingActions, actions);
  }
  
  static List<Map<String, dynamic>> getOfflineActions() {
    final actions = _box.read<List>(StorageKeys.pendingActions);
    if (actions == null) return [];
    return actions.map((action) => Map<String, dynamic>.from(action)).toList();
  }
  
  static void clearOfflineActions() {
    _box.remove(StorageKeys.pendingActions);
  }
  
  // App Settings
  static bool get isDarkMode => _box.read(StorageKeys.isDarkMode) ?? false;
  static set isDarkMode(bool value) => _box.write(StorageKeys.isDarkMode, value);
  
  static double get fontSize => _box.read(StorageKeys.fontSize) ?? 14.0;
  static set fontSize(double value) => _box.write(StorageKeys.fontSize, value);
  
  static String get language => _box.read(StorageKeys.language) ?? 'en';
  static set language(String value) => _box.write(StorageKeys.language, value);
  
  static bool get offlineMode => _box.read(StorageKeys.offlineMode) ?? false;
  static set offlineMode(bool value) => _box.write(StorageKeys.offlineMode, value);
  
  // Utility Methods
  static DateTime? get lastSync {
    final syncString = _box.read<String>(StorageKeys.lastSync);
    return syncString != null ? DateTime.parse(syncString) : null;
  }
  
  static void clearAll() {
    _box.erase();
  }
  
  static bool hasKey(String key) {
    return _box.hasData(key);
  }
  
  static T? read<T>(String key) {
    return _box.read<T>(key);
  }
  
  static void write(String key, dynamic value) {
    _box.write(key, value);
  }
  
  static void remove(String key) {
    _box.remove(key);
  }
}