import 'dart:async';

import 'package:flutter/material.dart';

import 'data/candidature_repository.dart';
import 'data/seance_repository.dart';
import 'models/seance_sportive.dart';
import 'state/candidature_controller.dart';
import 'state/seance_controller.dart';
import 'ui/accueil_page.dart';

const modeDemonstrationTp1 = bool.fromEnvironment(
  'DEMO_TP1',
  defaultValue: false,
);
const utiliserRepositoryMemoire = bool.fromEnvironment(
  'USE_MEMORY_REPOSITORY',
  defaultValue: false,
);

void main() {
  final SeanceRepository repository;
  if (modeDemonstrationTp1) {
    repository = MemorySeanceRepository(
      initiales: _seancesDemoTp1,
    );
  } else if (utiliserRepositoryMemoire) {
    repository = MemorySeanceRepository();
  } else {
    repository = SqliteSeanceRepository();
  }
  runApp(SportTrackApp(
    repository: repository,
    modeDemonstrationTp1: modeDemonstrationTp1,
  ));
}

final List<SeanceSportive> _seancesDemoTp1 = List.unmodifiable([
  SeanceSportive(
    id: 1,
    activite: Activite.course,
    date: DateTime(2026, 1, 12),
    dureeMinutes: 45,
    calories: 420,
    intensite: Intensite.moderee,
    lieu: 'Parc',
    notes: '',
    dateCreation: DateTime(2026, 1, 12),
    dateModification: DateTime(2026, 1, 12),
  ),
  SeanceSportive(
    id: 2,
    activite: Activite.natation,
    date: DateTime(2026, 1, 18),
    dureeMinutes: 60,
    calories: 500,
    intensite: Intensite.elevee,
    lieu: 'Piscine',
    notes: '',
    dateCreation: DateTime(2026, 1, 18),
    dateModification: DateTime(2026, 1, 18),
  ),
]);

class SportTrackApp extends StatefulWidget {
  const SportTrackApp({
    required this.repository,
    this.modeDemonstrationTp1 = false,
    super.key,
  });

  final SeanceRepository repository;
  final bool modeDemonstrationTp1;

  @override
  State<SportTrackApp> createState() => _SportTrackAppState();
}

class _SportTrackAppState extends State<SportTrackApp> {
  late final SeanceController _controller;

  @override
  void initState() {
    super.initState();
    _controller = SeanceController(widget.repository);
    unawaited(_controller.charger());
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(widget.repository.fermer());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SportTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315C54)),
      ),
      home: AccueilPage(
        controller: _controller,
        modeDemonstrationTp1: widget.modeDemonstrationTp1,
      ),
    );
  }
}

class PisteApp extends StatefulWidget {
  const PisteApp({
    required this.repository,
    this.modeDemonstrationTp1 = false,
    super.key,
  });

  final CandidatureRepository repository;
  final bool modeDemonstrationTp1;

  @override
  State<PisteApp> createState() => _PisteAppState();
}

class _PisteAppState extends State<PisteApp> {
  late final CandidatureController _controller;

  @override
  void initState() {
    super.initState();
    _controller = CandidatureController(widget.repository);
    unawaited(_controller.charger());
  }

  @override
  void dispose() {
    _controller.dispose();
    unawaited(widget.repository.fermer());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Piste',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF315C54)),
      ),
      home: AccueilPage(
        controller: _controller,
        modeDemonstrationTp1: widget.modeDemonstrationTp1,
      ),
    );
  }
}
