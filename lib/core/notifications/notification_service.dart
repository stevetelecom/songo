import 'package:flutter/foundation.dart';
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
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        const darwin = DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        );
        const settings = InitializationSettings(iOS: darwin);
        await _plugin.initialize(settings: settings);
      } else if (defaultTargetPlatform == TargetPlatform.android) {
        const android = AndroidInitializationSettings('@mipmap/ic_launcher');
        const settings = InitializationSettings(android: android);
        await _plugin.initialize(settings: settings);
      }
      _initialise = true;
    } catch (_) {
      // Plateforme non supportée (tests, web) : on ignore.
      _initialise = true;
    }
  }

  /// Demande la permission d'afficher des notifications.
  ///
  /// Retourne `true` si la permission est accordée (ou si la plateforme ne la
  /// requiert pas), `false` sinon. Sans effet sur le web et les tests.
  static Future<bool> demanderPermission() async {
    await initialiser();
    try {
      if (defaultTargetPlatform == TargetPlatform.android) {
        final android = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await android?.requestNotificationsPermission();
        return granted ?? true;
      }
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final ios = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await ios?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
      return true;
    } catch (_) {
      // Plateforme non supportée : on considère la permission accordée.
      return true;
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
      if (defaultTargetPlatform == TargetPlatform.android) {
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
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        const details = DarwinNotificationDetails();
        await _plugin.show(
          id: 0,
          title: titre,
          body: corps,
          notificationDetails: const NotificationDetails(iOS: details),
        );
      }
    } catch (_) {
      // Plateforme non supportée : on ignore silencieusement.
    }
  }

  /// Annule toutes les notifications.
  static Future<void> annulerTout() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {
      // Plateforme non supportée : on ignore.
    }
  }
}