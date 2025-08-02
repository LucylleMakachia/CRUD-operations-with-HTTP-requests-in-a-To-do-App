import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../models/todo_model.dart';

class HomeController extends GetxController {
  final GetConnect connect = GetConnect();
  final TextEditingController titleController = TextEditingController();
  final RxMap<int, Todo> todos = <int, Todo>{}.obs;
  final RxBool saving = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTodos();
  }

  void fetchTodos() async {
    try {
      final response = await connect.get('https://jsonplaceholder.typicode.com/todos');
      if (response.status.isOk) {
        final List<dynamic> jsonList = response.body;
        todos.value = {
          for (var item in jsonList) item['id']: Todo.fromJson(item)
        };
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to fetch todos: $e');
    }
  }

  void createTodo() async {
    if (titleController.text.isEmpty) {
      Get.snackbar('Error', 'Todo title cannot be empty.');
      return;
    }

    try {
      saving.value = true;
      final newTodo = Todo(title: titleController.text, completed: false, userId: 1, id: 0);
      final response = await connect.post(
        'https://jsonplaceholder.typicode.com/todos',
        newTodo.toJson(),
      );

      if (response.status.isOk) {
        final createdTodo = Todo.fromJson(response.body);
        todos.putIfAbsent(createdTodo.id, () => createdTodo);
        titleController.clear();
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to create todo: $e');
    } finally {
      saving.value = false;
    }
  }

  void updateTodoStatus(int todoId, bool isCompleted) async {
    try {
      saving.value = true;
      final todo = todos[todoId]?.copyWith(completed: isCompleted);
      if (todo == null) return;
      final response = await connect.put(
        'https://jsonplaceholder.typicode.com/todos/$todoId',
        todo.toJson(),
      );

      if (response.status.isOk) {
        todos[todoId] = todo;
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to update todo: $e');
    } finally {
      saving.value = false;
    }
  }

  void deleteTodo(int todoId) async {
    try {
      saving.value = true;
      final response = await connect.delete(
        'https://jsonplaceholder.typicode.com/todos/$todoId',
      );

      if (response.status.isOk) {
        todos.remove(todoId);
      }
    } catch (e) {
      Get.snackbar('Error', 'Failed to delete todo: $e');
    } finally {
      saving.value = false;
    }
  }
}
