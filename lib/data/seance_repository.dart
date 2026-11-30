import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/seance_sportive.dart';

abstract interface class SeanceRepository {
  Future<List<SeanceSportive>> toutes();

  Future<SeanceSportive> enregistrer(SeanceSportive seance);

  Future<void> supprimer(int id);

  Future<void> fermer();
}

class MemorySeanceRepository implements SeanceRepository {
  MemorySeanceRepository({List<SeanceSportive> initiales = const []}) {
    for (final seance in initiales) {
      final id = seance.id ?? _prochainId;
      _elements[id] = seance.copyWith(id: id);
      if (id >= _prochainId) _prochainId = id + 1;
    }
  }

  final Map<int, SeanceSportive> _elements = {};
  int _prochainId = 1;

  @override
  Future<List<SeanceSportive>> toutes() async {
    final result = _elements.values.toList()
      ..sort((a, b) {
        final dateComparaison =
            b.dateModification.compareTo(a.dateModification);
        return dateComparaison != 0
            ? dateComparaison
            : b.id!.compareTo(a.id!);
      });
    return List.unmodifiable(result);
  }

  @override
  Future<SeanceSportive> enregistrer(SeanceSportive seance) async {
    final id = seance.id;
    if (id != null && !_elements.containsKey(id)) return seance;

    final nouvelId = id ?? _prochainId++;
    final enregistree = seance.copyWith(id: nouvelId);
    _elements[nouvelId] = enregistree;
    return enregistree;
  }

  @override
  Future<void> supprimer(int id) async {
    _elements.remove(id);
  }

  @override
  Future<void> fermer() async {}
}

class SqliteSeanceRepository implements SeanceRepository {
  SqliteSeanceRepository({
    Future<Database> Function()? ouvrirBase,
    String? cheminBase,
  }) : _ouvrirBase =
            ouvrirBase ?? (() => _ouvrirBaseLocale(cheminBase: cheminBase));

  final Future<Database> Function() _ouvrirBase;
  Future<Database>? _base;

  static Future<Database> _ouvrirBaseLocale({String? cheminBase}) async {
    final chemin =
        cheminBase ?? p.join(await getDatabasesPath(), 'sport_track.db');
    return openDatabase(
      chemin,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE seances_sportives (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            activite TEXT NOT NULL,
            date TEXT NOT NULL,
            duree_minutes INTEGER NOT NULL,
            calories INTEGER NOT NULL,
            intensite TEXT NOT NULL,
            lieu TEXT NOT NULL,
            notes TEXT NOT NULL,
            date_creation TEXT NOT NULL,
            date_modification TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<Database> get _database => _base ??= _ouvrirBase();

  @override
  Future<List<SeanceSportive>> toutes() async {
    final db = await _database;
    final lignes = await db.query(
      'seances_sportives',
      orderBy: 'date_modification DESC, id DESC',
    );
    return lignes.map(SeanceSportive.fromDatabase).toList();
  }

  @override
  Future<SeanceSportive> enregistrer(SeanceSportive seance) async {
    final db = await _database;
    final valeurs = seance.toDatabase();
    final id = seance.id;

    if (id == null) {
      final nouvelId = await db.insert('seances_sportives', valeurs);
      return seance.copyWith(id: nouvelId);
    }

    await db.update(
      'seances_sportives',
      valeurs,
      where: 'id = ?',
      whereArgs: [id],
    );
    return seance;
  }

  @override
  Future<void> supprimer(int id) async {
    final db = await _database;
    await db.delete(
      'seances_sportives',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> fermer() async {
    final db = await _base;
    if (db != null) {
      await db.close();
      _base = null;
    }
  }
}
