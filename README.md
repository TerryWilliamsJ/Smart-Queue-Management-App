# Queuely - Smart Queue Management App

A comprehensive Flutter application for managing queues at hospitals, banks, canteens, and service centers with real-time updates, push notifications, and admin controls.

## Features

### User Features
- Generate digital tokens for service counters
- Real-time queue position tracking
- Estimated waiting time (ETA) calculation
- Push notifications when turn is near
- Token history view
- Smooth animations and modern UI

### Admin Features
- Admin login and authentication
- Call next token functionality
- Mark current token as completed
- Pause/Resume queue operations
- Dashboard with live statistics
- Create and manage multiple queues

## Tech Stack

- **Frontend**: Flutter (Material 3)
- **Backend**: Firebase
  - Authentication
  - Firestore (real-time database)
  - Cloud Messaging (push notifications)
  - Cloud Functions (queue logic)
- **State Management**: Provider
- **Real-time Updates**: StreamBuilder

## Project Structure

```
lib/
├── models/           # Data models
│   ├── token_model.dart
│   ├── user_model.dart
│   ├── queue_model.dart
│   └── admin_model.dart
├── providers/        # State management
│   ├── auth_provider.dart
│   └── queue_provider.dart
├── screens/          # UI screens
│   ├── auth/
│   │   └── login_screen.dart
│   ├── user/
│   │   └── token_screen.dart
│   └── admin/
│       └── admin_dashboard.dart
├── services/         # Business logic
│   └── notification_service.dart
├── utils/            # Utilities
│   └── constants.dart
└── widgets/          # Reusable components
    ├── custom_button.dart
    ├── custom_text_field.dart
    ├── token_card.dart
    ├── queue_selector.dart
    ├── queue_card.dart
    └── admin_controls.dart
```

## Firebase Setup

### 1. Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication, Firestore, and Cloud Messaging

### 2. Configure Firebase in Flutter
1. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) to respective folders
2. Update Firebase configuration in `lib/main.dart`

### 3. Deploy Firestore Rules
```bash
firebase deploy --only firestore:rules
```

### 4. Deploy Cloud Functions
```bash
cd functions
npm install
firebase deploy --only functions
```

## Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd queuely
   ```

2. **Install Flutter dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Follow Firebase setup instructions above

4. **Run the app**
   ```bash
   flutter run
   ```

## Firebase Collections

### Users Collection
```json
{
  "email": "user@example.com",
  "name": "John Doe",
  "phone": "+1234567890",
  "isAdmin": false,
  "createdAt": "2023-01-01T00:00:00.000Z"
}
```

### Queues Collection
```json
{
  "name": "Main Counter",
  "description": "General service counter",
  "adminId": "admin_uid",
  "currentToken": 5,
  "pendingTokens": [6, 7, 8],
  "isActive": true,
  "avgProcessingTime": 5,
  "createdAt": "2023-01-01T00:00:00.000Z"
}
```

### Tokens Collection
```json
{
  "userId": "user_uid",
  "queueId": "queue_id",
  "tokenNumber": 1,
  "status": "pending|called|completed",
  "createdAt": "2023-01-01T00:00:00.000Z",
  "calledAt": "2023-01-01T00:05:00.000Z",
  "completedAt": "2023-01-01T00:10:00.000Z"
}
```

## Queue Logic

### ETA Calculation
```
ETA = avgProcessingTime × (usersAhead + 1)
```

### Real-time Updates
- Queue changes trigger automatic token status updates
- Users receive notifications when their turn is called
- Admins get live dashboard updates

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.
