import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:piste/data/seance_repository.dart';
import 'package:piste/models/seance_sportive.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'fake_repository.dart';

void main() {
  late Directory dossierTemporaire;
  late SqliteSeanceRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    dossierTemporaire =
        await Directory.systemTemp.createTemp('sport_track_sqlite_test_');
    repository = SqliteSeanceRepository(
      cheminBase: p.join(dossierTemporaire.path, 'sport_track_test.db'),
    );
  });

  tearDown(() async {
    await repository.fermer();
    await dossierTemporaire.delete(recursive: true);
  });

  SeanceSportive creerSeance({
    int? id,
    Activite activite = Activite.course,
    int dureeMinutes = 45,
    int calories = 420,
    Intensite intensite = Intensite.elevee,
  }) {
    final date = DateTime(2026, 2, 1, 18);
    return SeanceSportive(
      id: id,
      activite: activite,
      date: date,
      dureeMinutes: dureeMinutes,
      calories: calories,
      intensite: intensite,
      lieu: 'Parc',
      notes: 'Sortie longue',
      dateCreation: date,
      dateModification: date,
    );
  }

  test('SQLite crée, lit, modifie et supprime une séance', () async {
    final seanceCreee = await repository.enregistrer(creerSeance());

    expect(seanceCreee.id, isNotNull);
    var seances = await repository.toutes();
    expect(seances, hasLength(1));
    expect(seances.single.id, seanceCreee.id);
    expect(seances.single.activite, Activite.course);
    expect(seances.single.dureeMinutes, 45);
    expect(seances.single.calories, 420);

    final seanceModifiee = seanceCreee.copyWith(
      activite: Activite.natation,
      dureeMinutes: 60,
      calories: 500,
      intensite: Intensite.moderee,
      dateModification: DateTime(2026, 2, 2),
    );
    await repository.enregistrer(seanceModifiee);
    seances = await repository.toutes();
    expect(seances, hasLength(1));
    expect(seances.single.activite, Activite.natation);
    expect(seances.single.dureeMinutes, 60);
    expect(seances.single.calories, 500);
    expect(seances.single.intensite, Intensite.moderee);

    await repository.supprimer(seanceCreee.id!);
    expect(await repository.toutes(), isEmpty);
  });

  test('le repository mémoire crée, lit, modifie et supprime', () async {
    final memoire = MemorySeanceRepository();
    final creee = await memoire.enregistrer(creerSeance());

    expect((await memoire.toutes()).single.activite, Activite.course);

    await memoire.enregistrer(
      creee.copyWith(
        activite: Activite.musculation,
        dureeMinutes: 50,
        calories: 350,
        dateModification: DateTime(2026, 2, 2),
      ),
    );
    final seances = await memoire.toutes();
    expect(seances.single.activite, Activite.musculation);
    expect(seances.single.dureeMinutes, 50);
    expect(seances.single.calories, 350);

    await memoire.supprimer(creee.id!);
    expect(await memoire.toutes(), isEmpty);
    await memoire.fermer();
  });

  test('le faux repository signale une erreur de lecture', () async {
    final faux = FakeSeanceRepository();
    faux.echecLecture = true;

    await expectLater(faux.toutes(), throwsStateError);
  });

  test('le repository mémoire retourne ses initiales en ordre', () async {
    final ancienne = creerSeance(
      id: 1,
      activite: Activite.marche,
    ).copyWith(dateModification: DateTime(2026, 2, 1));
    final recente = creerSeance(
      id: 2,
      activite: Activite.cyclisme,
    ).copyWith(dateModification: DateTime(2026, 2, 2));
    final memoire = MemorySeanceRepository(initiales: [ancienne, recente]);

    final seances = await memoire.toutes();

    expect(seances, hasLength(2));
    expect(seances.first.activite, Activite.cyclisme);
  });
}
