import 'package:flutter/foundation.dart';

import '../data/seance_repository.dart';
import '../models/seance_sportive.dart';

class SeanceController extends ChangeNotifier {
  SeanceController(this._repository);

  final SeanceRepository _repository;
  List<SeanceSportive> _elements = [];
  EtatChargement _etat = EtatChargement.loading;
  String? _erreur;
  String _recherche = '';
  Activite? _filtreActivite;

  List<SeanceSportive> get elements => List.unmodifiable(_elements);
  EtatChargement get etat => _etat;
  String? get erreur => _erreur;
  String get recherche => _recherche;
  Activite? get filtreActivite => _filtreActivite;

  List<SeanceSportive> get seancesFiltrees {
    final rechercheNormalisee = _recherche.trim().toLowerCase();
    return _elements.where((seance) {
      final correspondRecherche = rechercheNormalisee.isEmpty ||
          seance.activite.libelle.toLowerCase().contains(rechercheNormalisee) ||
          seance.lieu.toLowerCase().contains(rechercheNormalisee);
      final correspondActivite = _filtreActivite == null ||
          seance.activite == _filtreActivite;
      return correspondRecherche && correspondActivite;
    }).toList();
  }

  int get nombreTotalSeances => _elements.length;

  int get dureeTotaleMinutes =>
      _elements.fold(0, (total, seance) => total + seance.dureeMinutes);

  int get caloriesTotales =>
      _elements.fold(0, (total, seance) => total + seance.calories);

  Map<Activite, int> get compteursParActivite => {
        for (final activite in Activite.values)
          activite: _elements
              .where((seance) => seance.activite == activite)
              .length,
      };

  Activite? get activiteLaPlusPratiquee {
    if (_elements.isEmpty) return null;

    Activite? activitePlusPratiquee;
    var nombreMaximum = 0;
    for (final activite in Activite.values) {
      final nombre = compteursParActivite[activite] ?? 0;
      if (nombre > nombreMaximum) {
        nombreMaximum = nombre;
        activitePlusPratiquee = activite;
      }
    }
    return activitePlusPratiquee;
  }

  Future<void> charger() async {
    _etat = EtatChargement.loading;
    _erreur = null;
    notifyListeners();
    try {
      _elements = await _repository.toutes();
      _etat =
          _elements.isEmpty ? EtatChargement.empty : EtatChargement.success;
    } catch (erreur) {
      _erreur = 'Impossible de charger les séances : $erreur';
      _etat = EtatChargement.error;
    } finally {
      notifyListeners();
    }
  }

  void definirRecherche(String valeur) {
    _recherche = valeur;
    notifyListeners();
  }

  void definirFiltreActivite(Activite? activite) {
    _filtreActivite = activite;
    notifyListeners();
  }

  SeanceSportive? trouverParId(int? id) {
    if (id == null) return null;
    for (final seance in _elements) {
      if (seance.id == id) return seance;
    }
    return null;
  }

  Future<void> enregistrer(SeanceSportive seance) async {
    try {
      await _repository.enregistrer(seance);
      await charger();
    } catch (erreur, trace) {
      _erreur = 'Impossible d’enregistrer la séance : $erreur';
      _etat = EtatChargement.error;
      notifyListeners();
      Error.throwWithStackTrace(erreur, trace);
    }
  }

  Future<void> supprimer(int id) async {
    try {
      await _repository.supprimer(id);
      await charger();
    } catch (erreur, trace) {
      _erreur = 'Impossible de supprimer la séance : $erreur';
      _etat = EtatChargement.error;
      notifyListeners();
      Error.throwWithStackTrace(erreur, trace);
    }
  }
}
