import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/i18n/textes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Page des règles, disponible hors-ligne et traduite.
class RulesScreen extends ConsumerWidget {
  const RulesScreen({super.key});

  /// Sections de la page, dans l'ordre d'affichage.
  static const List<(Cle titre, Cle contenu)> _sections =
      <(Cle titre, Cle contenu)>[
        (Cle.materielTitre, Cle.materielContenu),
        (Cle.tourTitre, Cle.tourContenu),
        (Cle.grandeCaseTitre, Cle.grandeCaseContenu),
        (Cle.prisesTitre, Cle.prisesContenu),
        (Cle.solidariteTitre, Cle.solidariteContenu),
        (Cle.interditsTitre, Cle.interditsContenu),
        (Cle.finTitre, Cle.finContenu),
      ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = ref.watch(textesProvider);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(t[Cle.reglesTitre], style: styleTitre(32)),
          const SizedBox(height: 8),
          Text(
            t[Cle.reglesSousTitre],
            style: const TextStyle(color: AppColors.discret),
          ),
          const SizedBox(height: 16),
          for (final section in _sections) ...[
            Card(
              color: AppColors.foret2,
              child: ExpansionTile(
                title: Text(
                  t[section.$1],
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: Text(
                      t[section.$2],
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
