class Constants {
  static const String appName = 'Queuely';
  static const String appVersion = '1.0.0';

  // Firebase Collections
  static const String usersCollection = 'users';
  static const String queuesCollection = 'queues';
  static const String tokensCollection = 'tokens';
  static const String adminsCollection = 'admins';
  static const String notificationsCollection = 'notifications';

  // Token Status
  static const String tokenPending = 'pending';
  static const String tokenCalled = 'called';
  static const String tokenCompleted = 'completed';

  // Queue Status
  static const String queueActive = 'active';
  static const String queuePaused = 'paused';

  // Notification Topics
  static String queueTopic(String queueId) => 'queue_$queueId';

  // Default Values
  static const int defaultProcessingTime = 5; // minutes
}
