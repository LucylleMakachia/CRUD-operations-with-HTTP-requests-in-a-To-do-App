import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../models/todo_model.dart';
import '../services/todo_service.dart';
import '../get_storage/storage_service.dart';

class TodoController extends GetxController {
  // Observable variables
  var todos = <Todo>[].obs;
  var isLoading = false.obs;
  var isSaving = false.obs;
  var isOffline = false.obs;
  
  // Text controller for adding new todos
  final TextEditingController textController = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    _loadCachedTodos();
    fetchTodos();
  }

  @override
  void onClose() {
    textController.dispose();
    super.onClose();
  }

  // Load cached todos from GetStorage
  void _loadCachedTodos() {
    final cachedTodos = StorageService.getCachedTodos();
    if (cachedTodos != null && cachedTodos.isNotEmpty) {
      todos.assignAll(cachedTodos);
    } else {
      // Load from persistent storage as fallback
      final storedTodos = StorageService.getTodos();
      if (storedTodos.isNotEmpty) {
        todos.assignAll(storedTodos);
      }
    }
  }

  // Fetch todos from API
  Future<void> fetchTodos() async {
    try {
      isLoading.value = true;
      isOffline.value = false;
      
      final fetchedTodos = await TodoService.fetchTodos();
      todos.assignAll(fetchedTodos);
      
      // Cache the fetched todos
      StorageService.cacheTodos(fetchedTodos);
      StorageService.saveTodos(fetchedTodos);
      
      // Process any pending offline actions
      await _processPendingActions();
      
    } catch (e) {
      isOffline.value = true;
      
      // Load from storage if online fetch fails
      final storedTodos = StorageService.getTodos();
      if (storedTodos.isNotEmpty) {
        todos.assignAll(storedTodos);
        Get.snackbar(
          'Offline Mode',
          'Showing cached todos. Some features may be limited.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.orange,
          colorText: Colors.white,
          duration: const Duration(seconds: 3),
        );
      } else {
        Get.snackbar(
          'Error',
          'Failed to fetch todos: $e',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      isLoading.value = false;
    }
  }

  // Create new todo
  Future<void> createTodo() async {
    if (textController.text.trim().isEmpty) {
      Get.snackbar(
        'Error',
        'Please enter a todo title',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSaving.value = true;
      
      if (isOffline.value) {
        // Handle offline creation
        await _createTodoOffline();
      } else {
        // Handle online creation
        await _createTodoOnline();
      }
      
    } catch (e) {
      // Fallback to offline mode
      await _createTodoOffline();
      
      Get.snackbar(
        'Offline Mode',
        'Todo saved locally. Will sync when online.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
      textController.clear();
    }
  }

  // Create todo online
  Future<void> _createTodoOnline() async {
    final newTodo = await TodoService.createTodo(textController.text.trim());
    
    // Add with unique ID
    final uniqueId = todos.isEmpty ? 1 : todos.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
    final todoWithUniqueId = newTodo.copyWith(id: uniqueId);
    
    todos.insert(0, todoWithUniqueId);
    
    // Save to storage
    StorageService.saveTodo(todoWithUniqueId);
    StorageService.cacheTodos(todos);
    
    Get.snackbar(
      'Success',
      'Todo created successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Create todo offline
  Future<void> _createTodoOffline() async {
    final uniqueId = todos.isEmpty ? 1 : todos.map((t) => t.id).reduce((a, b) => a > b ? a : b) + 1;
    
    final newTodo = Todo(
      id: uniqueId,
      userId: 1,
      title: textController.text.trim(),
      completed: false,
    );
    
    todos.insert(0, newTodo);
    
    // Save to storage
    StorageService.saveTodo(newTodo);
    
    // Save offline action for later sync
    StorageService.saveOfflineAction({
      'action': 'create',
      'todo': newTodo.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    Get.snackbar(
      'Offline Mode',
      'Todo saved locally. Will sync when online.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Update todo status
  Future<void> updateTodoStatus(Todo todo) async {
    try {
      isSaving.value = true;
      final updatedTodo = todo.copyWith(completed: !todo.completed);
      
      if (isOffline.value) {
        // Handle offline update
        await _updateTodoOffline(updatedTodo);
      } else {
        // Handle online update
        await _updateTodoOnline(updatedTodo);
      }
      
    } catch (e) {
      // Fallback to offline mode
      final updatedTodo = todo.copyWith(completed: !todo.completed);
      await _updateTodoOffline(updatedTodo);
      
      Get.snackbar(
        'Offline Mode',
        'Todo updated locally. Will sync when online.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  // Update todo online
  Future<void> _updateTodoOnline(Todo updatedTodo) async {
    await TodoService.updateTodo(updatedTodo);
    
    final index = todos.indexWhere((t) => t.id == updatedTodo.id);
    if (index != -1) {
      todos[index] = updatedTodo;
    }
    
    // Save to storage
    StorageService.saveTodo(updatedTodo);
    StorageService.cacheTodos(todos);
    
    Get.snackbar(
      'Success',
      'Todo updated successfully',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Update todo offline
  Future<void> _updateTodoOffline(Todo updatedTodo) async {
    final index = todos.indexWhere((t) => t.id == updatedTodo.id);
    if (index != -1) {
      todos[index] = updatedTodo;
    }
    
    // Save to storage
    StorageService.saveTodo(updatedTodo);
    
    // Save offline action for later sync
    StorageService.saveOfflineAction({
      'action': 'update',
      'todo': updatedTodo.toJson(),
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    Get.snackbar(
      'Offline Mode',
      'Todo updated locally. Will sync when online.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Delete todo
  Future<void> deleteTodo(Todo todo) async {
    try {
      isSaving.value = true;
      
      if (isOffline.value) {
        // Handle offline deletion
        await _deleteTodoOffline(todo);
      } else {
        // Handle online deletion
        await _deleteTodoOnline(todo);
      }
      
    } catch (e) {
      // Fallback to offline mode
      await _deleteTodoOffline(todo);
      
      Get.snackbar(
        'Offline Mode',
        'Todo deleted locally. Will sync when online.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
    } finally {
      isSaving.value = false;
    }
  }

  // Delete todo online
  Future<void> _deleteTodoOnline(Todo todo) async {
    final success = await TodoService.deleteTodo(todo.id);
    if (success) {
      todos.removeWhere((t) => t.id == todo.id);
      
      // Remove from storage
      StorageService.deleteTodo(todo.id);
      StorageService.cacheTodos(todos);
      
      Get.snackbar(
        'Success',
        'Todo deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
  }

  // Delete todo offline
  Future<void> _deleteTodoOffline(Todo todo) async {
    todos.removeWhere((t) => t.id == todo.id);
    
    // Remove from storage
    StorageService.deleteTodo(todo.id);
    
    // Save offline action for later sync
    StorageService.saveOfflineAction({
      'action': 'delete',
      'todoId': todo.id,
      'timestamp': DateTime.now().toIso8601String(),
    });
    
    Get.snackbar(
      'Offline Mode',
      'Todo deleted locally. Will sync when online.',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
    );
  }

  // Process pending offline actions when back online
  Future<void> _processPendingActions() async {
    final pendingActions = StorageService.getOfflineActions();
    if (pendingActions.isEmpty) return;

    try {
      for (final action in pendingActions) {
        final actionType = action['action'] as String;
        
        switch (actionType) {
          case 'create':
            final todoJson = action['todo'] as Map<String, dynamic>;
            await TodoService.createTodo(todoJson['title']);
            break;
          case 'update':
            final todoJson = action['todo'] as Map<String, dynamic>;
            final todo = Todo.fromJson(todoJson);
            await TodoService.updateTodo(todo);
            break;
          case 'delete':
            final todoId = action['todoId'] as int;
            await TodoService.deleteTodo(todoId);
            break;
        }
      }
      
      // Clear pending actions after successful sync
      StorageService.clearOfflineActions();
      
      Get.snackbar(
        'Sync Complete',
        '${pendingActions.length} offline actions synced successfully',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
      
    } catch (e) {
      Get.snackbar(
        'Sync Error',
        'Some offline actions failed to sync: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // Clear all local data
  void clearLocalData() {
    StorageService.clearAll();
    todos.clear();
    Get.snackbar(
      'Success',
      'All local data cleared',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
    );
  }

  // Get sync status
  String get syncStatus {
    final lastSync = StorageService.lastSync;
    if (lastSync == null) return 'Never synced';
    
    final difference = DateTime.now().difference(lastSync);
    if (difference.inMinutes < 1) return 'Just synced';
    if (difference.inHours < 1) return '${difference.inMinutes}m ago';
    if (difference.inDays < 1) return '${difference.inHours}h ago';
    return '${difference.inDays}d ago';
  }
}