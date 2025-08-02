# Flutter To-do App

A robust and modern To-do application built with Flutter, demonstrating CRUD (Create, Read, Update, Delete) operations using HTTP requests. The app utilizes the GetX framework for efficient state management and dependency injection.

## Objectives

This project was developed with the following objectives:

* **Mastering HTTP Requests:** Implement and handle HTTP requests using the `http` package, including GET, POST, PUT, and DELETE methods.
* **Data Modeling:** Create a data model (`Todo` class) to parse JSON data from the API and represent it within the application.
* **State Management:** Use the GetX framework to manage the application's state, ensuring a responsive and reactive user interface.
* **UI/UX Implementation:** Build a clean and intuitive user interface that allows users to seamlessly interact with their to-do list.

## Features

* **Fetch Todos:** On startup, the app fetches a list of to-do tasks from the API and displays them to the user.
* **Create a New Todo:** Users can add a new to-do item with a title, which is then sent to the server and reflected in the UI.
* **Update Todo Status:** Users can mark a to-do as completed or pending by checking or unchecking a box. This action sends a PUT request to the server to update the status.
* **Delete a Todo:** Users can delete a to-do item, triggering a DELETE request to the server and updating the UI accordingly.
* **Offline Support:** App works without internet connection and syncs when back online.
* **Local Storage:** Persistent data storage using GetStorage for offline functionality.
* **Smart Caching:** Intelligent caching system with automatic refresh.

***Every action in the app is directly saved to the server.***

## API Endpoint

This application uses a mock REST API for the to-do list data. No API key is required.

**API URL:** `https://jsonplaceholder.typicode.com/todos`

## Getting Started

Follow these steps to get the project up and running on your local machine.

### Prerequisites

* Flutter SDK installed and configured.
* An IDE with Flutter support (e.g., VS Code or Android Studio).
* A device or emulator to run the app.

### Installation

1. **Clone the repository:**

```bash
git clone https://github.com/LucylleMakachia/CRUD-operations-with-HTTP-requests-in-a-To-do-App.git
cd todo_app
```

2. **Install dependencies:**

```bash
flutter pub get
```

3. **Add Internet Permission:** Before running the app on Android, you must grant internet access. Open `android/app/src/main/AndroidManifest.xml` and add the following line just before the `<application>` tag:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

4. **Run the app:**

```bash
flutter run
```

## Project Structure

This project follows a feature-based folder structure using GetX with local storage capabilities.

```
lib/
├── controllers/
│   └── todo_controller.dart     # GetX Controller for state management
├── extensions/
│   └── context_extensions.dart  # Custom extension for widthTransformer
├── get_storage/                 # Local storage management
│   ├── storage_service.dart     # GetStorage service for local storage
│   └── storage_keys.dart        # Storage keys constants
├── models/
│   └── todo.dart               # Todo model with JSON serialization
├── services/
│   └── todo_service.dart       # HTTP service for API calls
├── screens/
│   └── home.dart              # Main home screen with GetX
├── widgets/
│   └── todos_list.dart        # Reusable TodosList widget
└── main.dart                  # App entry point with GetStorage init
```

## Dependencies

The following key packages were used in this project:

```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.6.6              # State management, dependency injection, and routing
  http: ^1.1.0             # For making HTTP requests to the REST API
  get_storage: ^2.1.1      # Quick, extra-light, and synchronous key-value storage
  cupertino_icons: ^1.0.2  # An icon pack for iOS-style icons
```

## Key Features Implementation

### HTTP Operations

- **GET** `/todos` - Fetch all todos from server
- **POST** `/todos` - Create new todo on server
- **PUT** `/todos/{id}` - Update todo status on server
- **DELETE** `/todos/{id}` - Delete todo from server

### State Management with GetX

```dart
// Observable variables
var todos = <Todo>[].obs;
var isLoading = false.obs;
var isSaving = false.obs;

// Reactive UI updates
Obx(() => controller.isLoading.value 
    ? CircularProgressIndicator()
    : TodosList())
```

### Local Storage with GetStorage

```dart
// Save todos locally
StorageService.saveTodos(todos);

// Load cached todos
final cachedTodos = StorageService.getCachedTodos();

// Offline actions queue
StorageService.saveOfflineAction(action);
```

## App Architecture

### Controller Layer
- **TodoController**: Manages all todo operations and state
- **Reactive Programming**: Uses GetX observables for real-time UI updates
- **Error Handling**: Comprehensive error management with user feedback

### Service Layer
- **TodoService**: Handles all HTTP requests to the API
- **StorageService**: Manages local data persistence and caching
- **Offline Queue**: Manages pending actions when offline

### Model Layer
- **Todo Model**: Immutable data class with JSON serialization
- **Type Safety**: Strong typing with null safety
- **Equality**: Proper equality comparison for efficient state management


## Advanced Features

### 🔄 Offline Support
- Works completely offline
- Queues actions for later sync
- Smart conflict resolution

### 📱 Smart Caching
- 1-hour cache expiry
- Background refresh
- Reduced API calls

### ⚙️ User Preferences
- Dark mode support
- Font size settings
- Language preferences

### 🔄 Auto Sync
- Automatic sync when back online
- Pending actions queue
- Sync status indicators

## Contributing

1. Fork the project
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- [JSONPlaceholder](https://jsonplaceholder.typicode.com/) for providing the mock API
- [GetX](https://pub.dev/packages/get) for the excellent state management solution
- [Flutter](https://flutter.dev/) for the amazing framework

## Contact

Your Name - [@your_twitter](https://twitter.com/your_twitter) - email@example.com

Project Link: [https://github.com/your-username/todo_app](https://github.com/your-username/todo_app)

---

**Built with ❤️ using Flutter and GetX**