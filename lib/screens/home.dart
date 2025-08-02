import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import '../controllers/todo_controller.dart';
import '../widgets/todo_list.dart';

/// The home screen of the app that displays a list of todos and allows the user
/// to add new todos.
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize the controller to access the todos from the API.
    final TodoController controller = Get.put(TodoController());

    return Obx(
      () => Scaffold(
        appBar: AppBar(
          title: const Text('The Master Plan'),
          actions: [
            // Show a saving indicator when the controller is saving.
            if (controller.isSaving.value)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Saving...',
                    style: Get.textTheme.labelLarge?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            // Refresh button
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: controller.fetchTodos,
            ),
          ],
        ),
        body: Center(
          child: SizedBox(
            // [context.widthTransformer] is a custom extension method that
            // divides the width of the screen by the given value.
            width: context.widthTransformer(dividedBy: 1.5),
            // Show a loading indicator while the todos are being fetched, and
            // then display the list of todos.
            child: controller.isLoading.value
                ? const CupertinoActivityIndicator()
                : const TodosList(),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          // Show a dialog to add a new todo.
          onPressed: () => Get.defaultDialog(
            titlePadding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            contentPadding: const EdgeInsets.all(16),
            title: 'Add Todo',
            content: TextField(
              controller: controller.textController,
              decoration: const InputDecoration(
                labelText: 'Todo',
                border: OutlineInputBorder(),
              ),
              autofocus: true,
              maxLines: 2,
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () {
                  // Create a new todo when the user taps the 'Add' button.
                  controller.createTodo();
                  Get.back();
                },
                child: const Text('Add'),
              ),
            ],
          ),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}