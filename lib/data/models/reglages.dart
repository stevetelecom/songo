import 'dart:convert';

/// Réglages locaux de l'application (sons, vibrations, langue, thème, notifications).
class Reglages {
  const Reglages({
    this.sons = true,
    this.vibrations = true,
    this.langue = 'fr',
    this.themeSombre = true,
    this.notifications = true,
  });

  final bool sons;
  final bool vibrations;

  /// Code de langue : 'fr' ou 'en'.
  final String langue;

  /// Thème sombre (true) ou clair (false).
  final bool themeSombre;

  /// Notifications activées (rappels, fin de partie).
  final bool notifications;

  Reglages copyWith({
    bool? sons,
    bool? vibrations,
    String? langue,
    bool? themeSombre,
    bool? notifications,
  }) {
    return Reglages(
      sons: sons ?? this.sons,
      vibrations: vibrations ?? this.vibrations,
      langue: langue ?? this.langue,
      themeSombre: themeSombre ?? this.themeSombre,
      notifications: notifications ?? this.notifications,
    );
  }

  Map<String, dynamic> toJson() => {
        'sons': sons,
        'vibrations': vibrations,
        'langue': langue,
        'themeSombre': themeSombre,
        'notifications': notifications,
      };

  factory Reglages.fromJson(Map<String, dynamic> json) {
    return Reglages(
      sons: json['sons'] as bool? ?? true,
      vibrations: json['vibrations'] as bool? ?? true,
      langue: json['langue'] as String? ?? 'fr',
      themeSombre: json['themeSombre'] as bool? ?? true,
      notifications: json['notifications'] as bool? ?? true,
    );
  }

  String encode() => jsonEncode(toJson());

  static Reglages decode(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const Reglages();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return Reglages.fromJson(map);
    } catch (_) {
      return const Reglages();
    }
  }
}
