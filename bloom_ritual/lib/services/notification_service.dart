import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();
    const settings = InitializationSettings(android: android, iOS: ios);

    // v21: initialize() pakai named parameter
    await _plugin.initialize(settings: settings);
  }

  static Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  /// Tampilkan reminder setiap hari.
  /// Catatan: v21 `periodicallyShow` sudah tidak punya parameter
  /// `hour`/`minute` — interval-nya dihitung dari saat dipanggil.
  /// Untuk jam spesifik, lihat catatan di bawah.
  static Future<void> scheduleDailyReminder() async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'ritual_reminder',
        'Pengingat Ritual',
        channelDescription: 'Pengingat harian ritual Bloom',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    // v21: periodicallyShow pakai named parameter
    await _plugin.periodicallyShow(
      id: 0,
      title: 'Waktunya ritual, Cantik 🌸',
      body: 'Yuk luangkan 5 menit untuk dirimu sendiri',
      repeatInterval: RepeatInterval.daily,
      notificationDetails: details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}
