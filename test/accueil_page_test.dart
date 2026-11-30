import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:piste/data/candidature_repository.dart';
import 'package:piste/main.dart';
import 'package:piste/models/candidature.dart';
import 'package:piste/models/seance_sportive.dart';
import 'package:piste/state/seance_controller.dart';
import 'package:piste/ui/accueil_page.dart';

import 'fake_repository.dart';

void main() {
  testWidgets('affiche les séances et le tableau de bord sportif',
      (tester) async {
    final repository = FakeSeanceRepository();
    final date = DateTime(2026, 3, 1, 18);
    await repository.enregistrer(
      SeanceSportive(
        activite: Activite.course,
        date: date,
        dureeMinutes: 45,
        calories: 420,
        intensite: Intensite.moderee,
        lieu: 'Parc',
        notes: '',
        dateCreation: date,
        dateModification: date,
      ),
    );
    final controller = SeanceController(repository);
    await tester.pumpWidget(
      MaterialApp(
        home: AccueilPage(controller: controller),
      ),
    );
    await controller.charger();
    await tester.pumpAndSettle();

    expect(find.text('Course'), findsOneWidget);
    expect(find.text('Parc • 45 min • 420 kcal'), findsOneWidget);

    await tester.tap(find.text('Tableau de bord'));
    await tester.pumpAndSettle();

    expect(find.text('Nombre de séances'), findsOneWidget);
    expect(find.text('Durée totale'), findsOneWidget);
    expect(find.text('Calories totales'), findsOneWidget);
    expect(find.text('Activité la plus pratiquée'), findsOneWidget);
    expect(find.text('45 min'), findsOneWidget);
    expect(find.text('420 kcal'), findsOneWidget);

    controller.dispose();
  });

  testWidgets('affiche l’état vide et refuse un formulaire vide',
      (tester) async {
    final repository = FakeCandidatureRepository();
    await tester.pumpWidget(PisteApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('Aucune candidature pour le moment.\n'
        'Ajoutez votre première candidature.'), findsOneWidget);

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Indiquez le nom de l’entreprise.'), findsOneWidget);
    expect(find.text('Indiquez le poste visé.'), findsOneWidget);
    expect(repository.elements, isEmpty);
  });

  testWidgets('ouvre le formulaire et signale une entreprise vide',
      (tester) async {
    final repository = FakeCandidatureRepository();
    await tester.pumpWidget(PisteApp(repository: repository));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    expect(find.text('Nouvelle candidature'), findsOneWidget);
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Développeur Flutter',
    );
    await tester.tap(find.text('Enregistrer'));
    await tester.pumpAndSettle();

    expect(find.text('Indiquez le nom de l’entreprise.'), findsOneWidget);
    expect(repository.elements, isEmpty);
  });

  testWidgets('le mode TP1 conserve ses deux candidatures statiques',
      (tester) async {
    final date = DateTime(2026, 1, 1);
    final repository = MemoryCandidatureRepository(
      initiales: [
        Candidature(
          id: 1,
          entreprise: 'Nexora',
          poste: 'Développeur Flutter',
          statut: Statut.envoyee,
          dateCreation: date,
          dateModification: date,
        ),
        Candidature(
          id: 2,
          entreprise: 'Asteria',
          poste: 'Développeur mobile',
          statut: Statut.entretien,
          dateCreation: date,
          dateModification: date,
        ),
      ],
    );
    await tester.pumpWidget(
      PisteApp(repository: repository, modeDemonstrationTp1: true),
    );
    await tester.pumpAndSettle();

    expect(find.byType(Card), findsNWidgets(2));
    await tester.tap(find.text('Ajouter'));
    await tester.pumpAndSettle();

    expect(find.text('Le mode TP1 affiche deux candidatures statiques.'),
        findsOneWidget);
    expect(await repository.toutes(), hasLength(2));
  });
}
