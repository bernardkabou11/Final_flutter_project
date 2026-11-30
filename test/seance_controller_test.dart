import 'package:flutter_test/flutter_test.dart';
import 'package:piste/models/seance_sportive.dart';
import 'package:piste/state/seance_controller.dart';

import 'fake_repository.dart';

void main() {
  late FakeSeanceRepository repository;
  late SeanceController controller;

  setUp(() {
    repository = FakeSeanceRepository();
    controller = SeanceController(repository);
  });

  tearDown(() {
    controller.dispose();
  });

  SeanceSportive creerSeance({
    int? id,
    Activite activite = Activite.course,
    int dureeMinutes = 45,
    int calories = 420,
    String lieu = 'Parc',
  }) {
    final date = DateTime(2026, 3, 1, 18);
    return SeanceSportive(
      id: id,
      activite: activite,
      date: date,
      dureeMinutes: dureeMinutes,
      calories: calories,
      intensite: Intensite.moderee,
      lieu: lieu,
      notes: '',
      dateCreation: date,
      dateModification: date,
    );
  }

  test('charge l’état vide et enregistre une séance', () async {
    await controller.charger();
    expect(controller.etat, EtatChargement.empty);
    expect(controller.nombreTotalSeances, 0);

    await controller.enregistrer(creerSeance());

    expect(controller.etat, EtatChargement.success);
    expect(controller.elements, hasLength(1));
    expect(controller.elements.single.id, 1);
  });

  test('modifie puis supprime une séance', () async {
    final creee = await repository.enregistrer(creerSeance());
    await controller.charger();

    await controller.enregistrer(
      creee.copyWith(
        activite: Activite.natation,
        dureeMinutes: 60,
        calories: 500,
        dateModification: DateTime(2026, 3, 2),
      ),
    );
    expect(controller.elements.single.activite, Activite.natation);

    await controller.supprimer(creee.id!);
    expect(controller.etat, EtatChargement.empty);
    expect(controller.elements, isEmpty);
  });

  test('recherche par activité et lieu puis filtre par activité', () async {
    await repository.enregistrer(creerSeance(
      activite: Activite.course,
      lieu: 'Parc',
    ));
    await repository.enregistrer(creerSeance(
      activite: Activite.natation,
      lieu: 'Piscine',
    ));
    await controller.charger();

    controller.definirRecherche('pisc');
    expect(controller.seancesFiltrees, hasLength(1));
    expect(controller.seancesFiltrees.single.activite, Activite.natation);

    controller.definirRecherche('');
    controller.definirFiltreActivite(Activite.course);
    expect(controller.seancesFiltrees, hasLength(1));
    expect(controller.seancesFiltrees.single.lieu, 'Parc');
  });

  test('calcule les statistiques autorisées', () async {
    await repository.enregistrer(creerSeance(
      activite: Activite.course,
      dureeMinutes: 45,
      calories: 420,
    ));
    await repository.enregistrer(creerSeance(
      activite: Activite.course,
      dureeMinutes: 30,
      calories: 280,
    ));
    await repository.enregistrer(creerSeance(
      activite: Activite.natation,
      dureeMinutes: 60,
      calories: 500,
    ));
    await controller.charger();

    expect(controller.nombreTotalSeances, 3);
    expect(controller.dureeTotaleMinutes, 135);
    expect(controller.caloriesTotales, 1200);
    expect(controller.activiteLaPlusPratiquee, Activite.course);
  });

  test('signale une erreur de chargement', () async {
    repository.echecLecture = true;

    await controller.charger();

    expect(controller.etat, EtatChargement.error);
    expect(controller.erreur, contains('Impossible de charger'));
  });

  test('trouve une séance par identifiant', () async {
    final creee = await repository.enregistrer(creerSeance());
    await controller.charger();

    expect(controller.trouverParId(creee.id)?.activite, Activite.course);
    expect(controller.trouverParId(999), isNull);
  });
}
