import 'dart:convert';

/// Statistiques locales du joueur.
class Statistiques {
  const Statistiques({
    this.partiesJouees = 0,
    this.victoires = 0,
    this.grainesCapturees = 0,
  });

  final int partiesJouees;
  final int victoires;
  final int grainesCapturees;

  Statistiques copyWith({
    int? partiesJouees,
    int? victoires,
    int? grainesCapturees,
  }) {
    return Statistiques(
      partiesJouees: partiesJouees ?? this.partiesJouees,
      victoires: victoires ?? this.victoires,
      grainesCapturees: grainesCapturees ?? this.grainesCapturees,
    );
  }

  Map<String, dynamic> toJson() => {
        'partiesJouees': partiesJouees,
        'victoires': victoires,
        'grainesCapturees': grainesCapturees,
      };

  factory Statistiques.fromJson(Map<String, dynamic> json) {
    return Statistiques(
      partiesJouees: (json['partiesJouees'] as num?)?.toInt() ?? 0,
      victoires: (json['victoires'] as num?)?.toInt() ?? 0,
      grainesCapturees: (json['grainesCapturees'] as num?)?.toInt() ?? 0,
    );
  }

  String encode() => jsonEncode(toJson());

  static Statistiques decode(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const Statistiques();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return Statistiques.fromJson(map);
    } catch (_) {
      return const Statistiques();
    }
  }
}
