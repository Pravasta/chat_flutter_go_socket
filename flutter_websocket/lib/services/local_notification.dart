import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

//Global access
final LocalNotification localNotification = LocalNotification();

class LocalNotification {
  static final LocalNotification _instance = LocalNotification._internal();

  factory LocalNotification() {
    return _instance;
  }

  LocalNotification._internal();

  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  /// Initialize notification service
  Future<void> initialize({
    Function(NotificationResponse)? onNotificationTapped,
  }) async {
    if (_isInitialized) return;

    try {
      // Set local timezone (optional, sesuaikan dengan kebutuhan)
      // tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      // Android initialization settings
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      // iOS initialization settings with proper error handling
      final DarwinInitializationSettings initializationSettingsDarwin =
          DarwinInitializationSettings(
            requestSoundPermission: true,
            requestBadgePermission: true,
            requestAlertPermission: true,
          );

      // macOS initialization settings (sama dengan iOS)
      final DarwinInitializationSettings initializationSettingsMacOS =
          DarwinInitializationSettings(
            requestSoundPermission: true,
            requestBadgePermission: true,
            requestAlertPermission: true,
          );

      final InitializationSettings initializationSettings =
          InitializationSettings(
            android: initializationSettingsAndroid,
            iOS: initializationSettingsDarwin,
            macOS: initializationSettingsMacOS,
          );

      await _flutterLocalNotificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse:
            onNotificationTapped ??
            (NotificationResponse response) {
              debugPrint('Notification tapped: ${response.payload}');
            },
      );

      // Create notification channels
      await _createNotificationChannels();

      _isInitialized = true;
      debugPrint('✅ Local Notification Service initialized');
    } catch (e, stack) {
      debugPrint('❌ Error initializing notification service: $e');
      debugPrint('Stack trace: $stack');
      // Don't rethrow - allow app to continue without notifications
      _isInitialized = false;
    }
  }

  /// Create notification channels untuk Android
  Future<void> _createNotificationChannels() async {
    const AndroidNotificationChannel defaultChannel =
        AndroidNotificationChannel(
          'default_channel',
          'Default Notifications',
          description: 'Channel for default notifications',
          importance: Importance.high,
          playSound: true,
          enableVibration: true,
        );

    const AndroidNotificationChannel scheduledChannel =
        AndroidNotificationChannel(
          'scheduled_channel',
          'Scheduled Notifications',
          description: 'Channel for scheduled notifications',
          importance: Importance.max,
          playSound: true,
          enableVibration: true,
        );

    final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
        _flutterLocalNotificationsPlugin
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();

    if (androidImplementation != null) {
      await androidImplementation.createNotificationChannel(defaultChannel);
      await androidImplementation.createNotificationChannel(scheduledChannel);
    }
  }

  /// Request notification permissions (Android 13+, iOS, macOS)
  Future<bool?> requestPermissions() async {
    if (!_isInitialized) {
      debugPrint(
        '⚠️ Notification service not initialized, skipping permission request',
      );
      return null;
    }

    try {
      // Android
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();

      if (androidImplementation != null) {
        final bool? granted = await androidImplementation
            .requestNotificationsPermission();
        debugPrint('✅ Android Notification permission granted: $granted');
        return granted;
      }

      // iOS
      final IOSFlutterLocalNotificationsPlugin? iosImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin
              >();

      if (iosImplementation != null) {
        final bool? granted = await iosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        debugPrint('✅ iOS Notification permission granted: $granted');
        return granted;
      }

      // macOS
      final MacOSFlutterLocalNotificationsPlugin? macosImplementation =
          _flutterLocalNotificationsPlugin
              .resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin
              >();

      if (macosImplementation != null) {
        final bool? granted = await macosImplementation.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        debugPrint('✅ macOS Notification permission granted: $granted');
        return granted;
      }

      debugPrint('⚠️ Platform tidak dikenali atau tidak support notifications');
      return null;
    } catch (e) {
      debugPrint('❌ Error requesting notification permissions: $e');
      return null;
    }
  }

  /// Show immediate notification
  Future<void> showNotification({
    int id = 0,
    required String title,
    required String body,
    String? payload,
    String channelId = 'default_channel',
    String channelName = 'Default Notifications',
    String? channelDescription,
    Importance importance = Importance.high,
    Priority priority = Priority.high,
  }) async {
    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription ?? 'Notification channel',
          importance: importance,
          priority: priority,
          showWhen: true,
        );

    final DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final DarwinNotificationDetails macOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    final NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
      macOS: macOSDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      id,
      title,
      body,
      notificationDetails,
      payload: payload,
    );
  }

  /// Cancel immediate notification by ID
  Future<void> cancelNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }

  /// Cancel all immediate notifications
  Future<void> cancelAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  /// Get pending notification requests
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    return await _flutterLocalNotificationsPlugin.pendingNotificationRequests();
  }

  /// Get active notifications (Android 6.0+, iOS 10.0+)
  Future<List<ActiveNotification>> getActiveNotifications() async {
    final List<ActiveNotification> activeNotifications =
        await _flutterLocalNotificationsPlugin.getActiveNotifications();
    return activeNotifications;
  }
}
