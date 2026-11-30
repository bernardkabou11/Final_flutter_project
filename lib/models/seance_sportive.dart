enum Activite {
  course,
  marche,
  cyclisme,
  natation,
  musculation,
  yoga,
  football,
  basketball,
  boxe,
  autre,
}

extension ActivitePresentation on Activite {
  String get libelle => switch (this) {
        Activite.course => 'Course',
        Activite.marche => 'Marche',
        Activite.cyclisme => 'Cyclisme',
        Activite.natation => 'Natation',
        Activite.musculation => 'Musculation',
        Activite.yoga => 'Yoga',
        Activite.football => 'Football',
        Activite.basketball => 'Basketball',
        Activite.boxe => 'Boxe',
        Activite.autre => 'Autre',
      };
}

enum Intensite {
  faible,
  moderee,
  elevee,
}

extension IntensitePresentation on Intensite {
  String get libelle => switch (this) {
        Intensite.faible => 'Faible',
        Intensite.moderee => 'Modérée',
        Intensite.elevee => 'Élevée',
      };
}

enum EtatChargement { loading, success, empty, error }

class SeanceSportive {
  const SeanceSportive({
    this.id,
    required this.activite,
    required this.date,
    required this.dureeMinutes,
    required this.calories,
    required this.intensite,
    required this.lieu,
    required this.notes,
    required this.dateCreation,
    required this.dateModification,
  });

  final int? id;
  final Activite activite;
  final DateTime date;
  final int dureeMinutes;
  final int calories;
  final Intensite intensite;
  final String lieu;
  final String notes;
  final DateTime dateCreation;
  final DateTime dateModification;

  SeanceSportive copyWith({
    int? id,
    Activite? activite,
    DateTime? date,
    int? dureeMinutes,
    int? calories,
    Intensite? intensite,
    String? lieu,
    String? notes,
    DateTime? dateCreation,
    DateTime? dateModification,
  }) {
    return SeanceSportive(
      id: id ?? this.id,
      activite: activite ?? this.activite,
      date: date ?? this.date,
      dureeMinutes: dureeMinutes ?? this.dureeMinutes,
      calories: calories ?? this.calories,
      intensite: intensite ?? this.intensite,
      lieu: lieu ?? this.lieu,
      notes: notes ?? this.notes,
      dateCreation: dateCreation ?? this.dateCreation,
      dateModification: dateModification ?? this.dateModification,
    );
  }

  Map<String, Object?> toDatabase() => {
        'activite': activite.name,
        'date': date.toIso8601String(),
        'duree_minutes': dureeMinutes,
        'calories': calories,
        'intensite': intensite.name,
        'lieu': lieu,
        'notes': notes,
        'date_creation': dateCreation.toIso8601String(),
        'date_modification': dateModification.toIso8601String(),
      };

  factory SeanceSportive.fromDatabase(Map<String, Object?> row) {
    final activiteName = row['activite'] as String;
    final activite = Activite.values.where(
      (value) => value.name == activiteName,
    );
    if (activite.isEmpty) {
      throw FormatException('Activité sportive inconnue : $activiteName');
    }

    final intensiteName = row['intensite'] as String;
    final intensite = Intensite.values.where(
      (value) => value.name == intensiteName,
    );
    if (intensite.isEmpty) {
      throw FormatException('Intensité sportive inconnue : $intensiteName');
    }

    final dateCreation = DateTime.parse(row['date_creation'] as String);
    return SeanceSportive(
      id: row['id'] as int?,
      activite: activite.first,
      date: DateTime.parse(row['date'] as String),
      dureeMinutes: row['duree_minutes'] as int,
      calories: row['calories'] as int,
      intensite: intensite.first,
      lieu: row['lieu'] as String? ?? '',
      notes: row['notes'] as String? ?? '',
      dateCreation: dateCreation,
      dateModification: DateTime.parse(
        row['date_modification'] as String? ?? row['date_creation'] as String,
      ),
    );
  }
}
