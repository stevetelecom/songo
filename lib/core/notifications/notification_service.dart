import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Service de notifications locales (rappels de fin de partie).
class ServiceNotifications {
  ServiceNotifications._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialise = false;

  /// Initialise le plugin de notifications.
  static Future<void> initialiser() async {
    if (_initialise) return;
    try {
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(settings: settings);
      _initialise = true;
    } catch (_) {
      // Plateforme non supportée (tests, web) : on ignore.
      _initialise = true;
    }
  }

  /// Affiche une notification de fin de partie si les notifications sont activées.
  static Future<void> notifierFinDePartie({
    required bool notificationsActives,
    required String titre,
    required String corps,
  }) async {
    if (!notificationsActives) return;
    await initialiser();
    try {
      const details = AndroidNotificationDetails(
        'songo_partie',
        'Partie terminée',
        channelDescription: 'Notifications de fin de partie Songo',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      );
      await _plugin.show(
        id: 0,
        title: titre,
        body: corps,
        notificationDetails: const NotificationDetails(android: details),
      );
    } catch (_) {
      // Plateforme non supportée : on ignore silencieusement.
    }
  }

  /// Annule toutes les notifications.
  static Future<void> annulerTout() async {
    await _plugin.cancelAll();
  }
}
