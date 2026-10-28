import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// ID notifikasi reminder harian
  static const int _dailyReminderId = 1001;

  /// Key untuk menyimpan jam reminder di SharedPreferences (opsional,
  /// berguna untuk UI yang menampilkan jam tersimpan)
  static const String prefsKeyReminderHour = 'reminder_hour';
  static const String prefsKeyReminderMinute = 'reminder_minute';

  // ═══════════════════════════════════════════════════════════
  // INIT
  // ═══════════════════════════════════════════════════════════
  static Future<void> init() async {
    // 1. Inisialisasi timezone database
    tz.initializeTimeZones();
    try {
      final TimezoneInfo timeZoneInfo =
          await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (e) {
      // Fallback: pakai UTC kalau gagal deteksi timezone
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    // 2. Inisialisasi plugin
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    // v21: initialize() pakai named parameter
    await _plugin.initialize(settings: settings);

    // 3. Buat notification channel untuk Android 8+
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'ritual_reminder',
            'Pengingat Ritual',
            description: 'Pengingat harian ritual Bloom',
            importance: Importance.high,
          ),
        );
  }

  // ═══════════════════════════════════════════════════════════
  // PERMISSION
  // ═══════════════════════════════════════════════════════════
  static Future<bool> requestPermission() async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final ios = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();

    bool granted = true;

    if (android != null) {
      final notif = await android.requestNotificationsPermission() ?? false;
      // Untuk Android 12+ (exact alarm), perlu request terpisah
      await android.requestExactAlarmsPermission();
      granted = granted && notif;
    }

    if (ios != null) {
      final notif =
          await ios.requestPermissions(alert: true, badge: true, sound: true) ??
          false;
      granted = granted && notif;
    }

    return granted;
  }

  // ═══════════════════════════════════════════════════════════
  // SCHEDULE DAILY REMINDER (zonedSchedule + repeat harian)
  // ═══════════════════════════════════════════════════════════
  /// Jadwalkan reminder harian pada jam [hour]:[minute] (waktu lokal).
  /// Akan otomatis berulang setiap hari.
  static Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    // 1. Hitung waktu berikutnya
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // Jika waktu hari ini sudah lewat, jadwalkan untuk besok
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    // 2. Batalkan dulu reminder lama agar tidak dobel
    await cancelDailyReminder();

    // 3. Siapkan details
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'ritual_reminder',
        'Pengingat Ritual',
        channelDescription: 'Pengingat harian ritual Bloom',
        importance: Importance.high,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: DarwinNotificationDetails(),
    );

    // 4. Jadwalkan
    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: 'Waktunya ritual, Cantik 🌸',
      body: 'Yuk luangkan 5 menit untuk dirimu sendiri',
      scheduledDate: scheduledDate,
      notificationDetails:
          details, // Pastikan pakai 'notificationDetails:' bukan 'details:'
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ═══════════════════════════════════════════════════════════
  // CANCEL
  // ═══════════════════════════════════════════════════════════
  static Future<void> cancelDailyReminder() async {
    await _plugin.cancel(id: _dailyReminderId);
  }

  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  // ═══════════════════════════════════════════════════════════
  // HELPER: Cek apakah reminder sudah dijadwalkan
  // ═══════════════════════════════════════════════════════════
  static Future<bool> isDailyReminderActive() async {
    final pending = await _plugin.pendingNotificationRequests();
    return pending.any((n) => n.id == _dailyReminderId);
  }
}
