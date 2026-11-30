import 'package:flutter/material.dart';

import '../models/candidature.dart' hide EtatChargement;
import '../models/seance_sportive.dart';
import '../state/candidature_controller.dart';
import '../state/seance_controller.dart';
import 'candidature_detail_page.dart';
import 'candidature_form_page.dart';
import 'seance_detail_page.dart';
import 'seance_form_page.dart';

class AccueilPage extends StatefulWidget {
  const AccueilPage({
    required this.controller,
    this.modeDemonstrationTp1 = false,
    super.key,
  });

  final Object controller;
  final bool modeDemonstrationTp1;

  @override
  State<AccueilPage> createState() => _AccueilPageState();
}

class _AccueilPageState extends State<AccueilPage> {
  final _rechercheController = TextEditingController();
  int _onglet = 0;

  bool get _modeSportif => widget.controller is SeanceController;

  CandidatureController get _candidatureController =>
      widget.controller as CandidatureController;

  SeanceController get _seanceController =>
      widget.controller as SeanceController;

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  Future<void> _ouvrirFormulaire() async {
    if (_modeSportif) {
      await Navigator.of(context).push<void>(
        MaterialPageRoute(
          builder: (_) => SeanceFormPage(controller: _seanceController),
        ),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            CandidatureFormPage(controller: _candidatureController),
      ),
    );
  }

  void _informerModeDemonstration() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _modeSportif
              ? 'Le mode démonstration affiche deux séances statiques.'
              : 'Le mode TP1 affiche deux candidatures statiques.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeSportif ? 'SportTrack' : 'Piste'),
        centerTitle: false,
      ),
      body: _onglet == 0 ? _construireListe() : _construireBilan(),
      floatingActionButton: _onglet == 0
          ? FloatingActionButton.extended(
              onPressed: widget.modeDemonstrationTp1
                  ? _informerModeDemonstration
                  : _ouvrirFormulaire,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _onglet,
        onDestinationSelected: (index) => setState(() => _onglet = index),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.fitness_center_outlined),
            label: _modeSportif ? 'Séances' : 'Candidatures',
          ),
          NavigationDestination(
            icon: const Icon(Icons.insights_outlined),
            label: _modeSportif ? 'Tableau de bord' : 'Bilan',
          ),
        ],
      ),
    );
  }

  Widget _construireListe() {
    return ListenableBuilder(
      listenable: widget.controller as ChangeNotifier,
      builder: (context, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: TextField(
                controller: _rechercheController,
                onChanged: _modeSportif
                    ? _seanceController.definirRecherche
                    : _candidatureController.definirRecherche,
                decoration: InputDecoration(
                  labelText: _modeSportif
                      ? 'Rechercher une activité ou un lieu'
                      : 'Rechercher une entreprise ou un poste',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _rechercheController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Effacer la recherche',
                          onPressed: () {
                            _rechercheController.clear();
                            if (_modeSportif) {
                              _seanceController.definirRecherche('');
                            } else {
                              _candidatureController.definirRecherche('');
                            }
                          },
                          icon: const Icon(Icons.clear),
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _modeSportif
                  ? DropdownButtonFormField<String>(
                      value:
                          _seanceController.filtreActivite?.name ?? 'toutes',
                      decoration:
                          const InputDecoration(labelText: 'Filtrer par activité'),
                      items: [
                        const DropdownMenuItem<String>(
                          value: 'toutes',
                          child: Text('Toutes les activités'),
                        ),
                        ...Activite.values.map(
                          (activite) => DropdownMenuItem<String>(
                            value: activite.name,
                            child: Text(activite.libelle),
                          ),
                        ),
                      ],
                      onChanged: (valeur) {
                        final activite = Activite.values.where(
                          (element) => element.name == valeur,
                        );
                        _seanceController.definirFiltreActivite(
                          activite.isEmpty ? null : activite.first,
                        );
                      },
                    )
                  : DropdownButtonFormField<String>(
                      value:
                          _candidatureController.filtreStatut?.name ?? 'tous',
                      decoration:
                          const InputDecoration(labelText: 'Filtrer par statut'),
                      items: [
                        const DropdownMenuItem<String>(
                          value: 'tous',
                          child: Text('Tous les statuts'),
                        ),
                        ...Statut.values.map(
                          (statut) => DropdownMenuItem<String>(
                            value: statut.name,
                            child: Text(statut.libelle),
                          ),
                        ),
                      ],
                      onChanged: (valeur) {
                        final statut = Statut.values.where(
                          (element) => element.name == valeur,
                        );
                        _candidatureController.definirFiltreStatut(
                          statut.isEmpty ? null : statut.first,
                        );
                      },
                    ),
            ),
            Expanded(child: _contenuListe(context)),
          ],
        );
      },
    );
  }

  Widget _contenuListe(BuildContext context) {
    if (_modeSportif) {
      return switch (_seanceController.etat) {
        EtatChargement.loading => const Center(
            child: CircularProgressIndicator(),
          ),
        EtatChargement.error => _etatErreur(),
        EtatChargement.empty => _etatVide(),
        EtatChargement.success => _listeChargee(context),
      };
    }
    return switch (_candidatureController.etat.name) {
      'loading' => const Center(child: CircularProgressIndicator()),
      'error' => _etatErreur(),
      'empty' => _etatVide(),
      _ => _listeChargee(context),
    };
  }

  Widget _etatErreur() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 40),
            const SizedBox(height: 12),
            Text(
              _modeSportif
                  ? _seanceController.erreur ?? 'Une erreur est survenue.'
                  : _candidatureController.erreur ??
                      'Une erreur est survenue.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: _reessayer,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _reessayer() async {
    if (_modeSportif) {
      await _seanceController.charger();
    } else {
      await _candidatureController.charger();
    }
  }

  Widget _etatVide() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          _modeSportif
              ? 'Aucune séance pour le moment.\nAjoutez votre première séance.'
              : 'Aucune candidature pour le moment.\nAjoutez votre première candidature.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _listeChargee(BuildContext context) {
    if (_modeSportif) return _listeSeancesChargee(context);

    final candidatures = _candidatureController.candidaturesFiltrees;
    if (candidatures.isEmpty) {
      return const Center(
        child: Text('Aucune candidature ne correspond à ces critères.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      itemCount: candidatures.length,
      itemBuilder: (context, index) {
        final candidature = candidatures[index];
        return Card(
          child: ListTile(
            title: Text(
              candidature.poste,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${candidature.entreprise} • ${candidature.statut.libelle}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: widget.modeDemonstrationTp1
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      builder: (_) => CandidatureDetailPage(
                        controller: _candidatureController,
                        candidature: candidature,
                      ),
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _listeSeancesChargee(BuildContext context) {
    final seances = _seanceController.seancesFiltrees;
    if (seances.isEmpty) {
      return const Center(
        child: Text('Aucune séance ne correspond à ces critères.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      itemCount: seances.length,
      itemBuilder: (context, index) {
        final seance = seances[index];
        return Card(
          child: ListTile(
            title: Text(
              seance.activite.libelle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${seance.lieu.isEmpty ? "Lieu non renseigné" : seance.lieu}'
              ' • ${seance.dureeMinutes} min • ${seance.calories} kcal',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Text(seance.intensite.libelle),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                builder: (_) => SeanceDetailPage(
                  controller: _seanceController,
                  seance: seance,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _construireBilan() {
    if (_modeSportif) return _construireTableauDeBordSportif();
    return ListenableBuilder(
      listenable: _candidatureController,
      builder: (context, _) {
        final compteurs = _candidatureController.compteursParStatut;
        final total = _candidatureController.elements.length;
        final relances = _candidatureController.elements
            .where((item) =>
                item.prochaineRelance != null &&
                !item.prochaineRelance!.isBefore(DateUtils.dateOnly(DateTime.now())))
            .length;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.work_outline),
                title: const Text('Total des candidatures'),
                trailing: Text(
                  '$total',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('Relances à venir'),
                trailing: Text(
                  '$relances',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(8, 16, 8, 4),
              child: Text('Par statut'),
            ),
            ...Statut.values.map(
              (statut) => Card(
                child: ListTile(
                  title: Text(statut.libelle),
                  trailing: Text('${compteurs[statut] ?? 0}'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _construireTableauDeBordSportif() {
    return ListenableBuilder(
      listenable: _seanceController,
      builder: (context, _) {
        final activite =
            _seanceController.activiteLaPlusPratiquee?.libelle ??
                'Aucune activité';
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.fitness_center_outlined),
                title: const Text('Nombre de séances'),
                trailing: Text(
                  '${_seanceController.nombreTotalSeances}',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Durée totale'),
                trailing: Text(
                  '${_seanceController.dureeTotaleMinutes} min',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.local_fire_department_outlined),
                title: const Text('Calories totales'),
                trailing: Text(
                  '${_seanceController.caloriesTotales} kcal',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.emoji_events_outlined),
                title: const Text('Activité la plus pratiquée'),
                trailing: Text(
                  activite,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
