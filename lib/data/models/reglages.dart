import 'dart:convert';

/// Réglages locaux de l'application (sons, vibrations, langue).
class Reglages {
  const Reglages({
    this.sons = true,
    this.vibrations = true,
    this.langue = 'fr',
  });

  final bool sons;
  final bool vibrations;

  /// Code de langue : 'fr' ou 'en'.
  final String langue;

  Reglages copyWith({bool? sons, bool? vibrations, String? langue}) {
    return Reglages(
      sons: sons ?? this.sons,
      vibrations: vibrations ?? this.vibrations,
      langue: langue ?? this.langue,
    );
  }

  Map<String, dynamic> toJson() => {
        'sons': sons,
        'vibrations': vibrations,
        'langue': langue,
      };

  factory Reglages.fromJson(Map<String, dynamic> json) {
    return Reglages(
      sons: json['sons'] as bool? ?? true,
      vibrations: json['vibrations'] as bool? ?? true,
      langue: json['langue'] as String? ?? 'fr',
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
