import 'package:flutter/material.dart';

import '../models/seance_sportive.dart';
import '../state/seance_controller.dart';
import 'seance_form_page.dart';

class SeanceDetailPage extends StatelessWidget {
  const SeanceDetailPage({
    required this.controller,
    required this.seance,
    super.key,
  });

  final SeanceController controller;
  final SeanceSportive seance;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final actuelle = controller.trouverParId(seance.id) ?? seance;
        return Scaffold(
          appBar: AppBar(title: const Text('Détail de la séance')),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                actuelle.activite.libelle,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              if (actuelle.lieu.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  actuelle.lieu,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
              const SizedBox(height: 20),
              _ligne('Activité', actuelle.activite.libelle),
              _ligne('Date', _date(actuelle.date)),
              _ligne('Durée', '${actuelle.dureeMinutes} minutes'),
              _ligne('Calories', '${actuelle.calories} kcal'),
              _ligne('Intensité', actuelle.intensite.libelle),
              _ligne('Lieu', actuelle.lieu.isEmpty ? 'Non renseigné' : actuelle.lieu),
              if (actuelle.notes.isNotEmpty) _ligne('Notes', actuelle.notes),
              _ligne('Créée le', _date(actuelle.dateCreation)),
              _ligne('Modifiée le', _date(actuelle.dateModification)),
            ],
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _supprimer(context, actuelle),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Supprimer'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _modifier(context, actuelle),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Modifier'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _ligne(String titre, String valeur) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          SelectableText(valeur),
        ],
      ),
    );
  }

  Future<void> _modifier(
    BuildContext context,
    SeanceSportive actuelle,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => SeanceFormPage(
          controller: controller,
          initiale: actuelle,
        ),
      ),
    );
  }

  Future<void> _supprimer(
    BuildContext context,
    SeanceSportive actuelle,
  ) async {
    final confirmer = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la séance ?'),
        content: Text(
          'La séance de ${actuelle.activite.libelle} sera supprimée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmer != true || !context.mounted || actuelle.id == null) return;
    try {
      await controller.supprimer(actuelle.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Séance supprimée.')),
        );
        Navigator.of(context).pop();
      }
    } catch (erreur) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            controller.erreur ?? 'Suppression impossible : $erreur',
          ),
        ),
      );
    }
  }

  String _date(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}
