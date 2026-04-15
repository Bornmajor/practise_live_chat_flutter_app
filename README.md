# practise_live_chat_flutter_app

A Flutter-based live chat application demonstrating real-time data synchronization using **Firebase Realtime Database** and **Dart Streams**.

## Features

*   **Role-Based Chat**: Simulate interactions between a "Client" and an "Agent" using predefined user keys.
*   **Real-Time Updates**: Utilizes `FirebaseDatabase` streams to listen for new messages and update the UI instantly without manual polling.
*   **Hybrid Networking**: 
    *   Uses the **Firebase SDK** for reactive data streaming.
    *   Uses **Dio** for handling RESTful operations like composing and deleting messages.
*   **Message Management**: Supports sending text messages and deleting existing entries from the database.
*   **Responsive UI**: A clean chat interface with distinct styling for sent and received messages, including keyboard-aware bottom navigation.

## Technical Overview

### Project Structure
*   `lib/services/firebase_service.dart`: The core logic for database interactions, combining the Firebase SDK and Dio.
*   `lib/presentation/chat_screen.dart`: Implements a `StreamBuilder` to reactively display message history.
*   `lib/data/message_type.dart`: Defines the `UserType` and `MessageType` enums used to route messages between participants.

### Key Dependencies
*   `firebase_core` & `firebase_database`: For the real-time backend.
*   `dio`: For optimized HTTP requests.

## Getting Started

### Prerequisites
1.  **Firebase Project**: Create a project in the Firebase Console.
2.  **Realtime Database**: Enable the Realtime Database and update the `_baseUrl` in `lib/services/firebase_service.dart` with your database URL.
3.  **Configuration**: Add your `google-services.json` (Android) or `GoogleService-Info.plist` (iOS) to the respective platform directories.

### Installation
1.  Clone the repository.
2.  Run `flutter pub get` to install dependencies.
3.  Run `flutter run` to launch the app.

## How it Works
The app uses a `Stream<List<Message>>` to monitor the `messages` node in Firebase. When a user sends a message, it is POSTed to the database; the stream automatically detects this change, filters the messages based on the current chat participants (Sender ID vs Receiver ID), and updates the `ListView` in real-time.

---
*This project was developed as a practice exercise for implementing live data streams in Flutter.*
