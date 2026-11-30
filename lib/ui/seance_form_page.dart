import 'package:flutter/material.dart';

import '../models/seance_sportive.dart';
import '../state/seance_controller.dart';

class SeanceFormPage extends StatefulWidget {
  const SeanceFormPage({
    required this.controller,
    this.initiale,
    super.key,
  });

  final SeanceController controller;
  final SeanceSportive? initiale;

  @override
  State<SeanceFormPage> createState() => _SeanceFormPageState();
}

class _SeanceFormPageState extends State<SeanceFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _dureeController;
  late final TextEditingController _caloriesController;
  late final TextEditingController _lieuController;
  late final TextEditingController _notesController;
  late Activite _activite;
  late Intensite _intensite;
  late DateTime _date;
  bool _enregistrement = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    final initiale = widget.initiale;
    _dureeController = TextEditingController(
      text: initiale?.dureeMinutes.toString() ?? '',
    );
    _caloriesController = TextEditingController(
      text: initiale?.calories.toString() ?? '0',
    );
    _lieuController = TextEditingController(text: initiale?.lieu ?? '');
    _notesController = TextEditingController(text: initiale?.notes ?? '');
    _activite = initiale?.activite ?? Activite.course;
    _intensite = initiale?.intensite ?? Intensite.moderee;
    _date = initiale?.date ?? DateTime.now();
  }

  @override
  void dispose() {
    _dureeController.dispose();
    _caloriesController.dispose();
    _lieuController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initiale == null
              ? 'Nouvelle séance'
              : 'Modifier la séance',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            DropdownButtonFormField<Activite>(
              initialValue: _activite,
              decoration: const InputDecoration(
                labelText: 'Activité *',
                border: OutlineInputBorder(),
              ),
              items: Activite.values
                  .map(
                    (activite) => DropdownMenuItem(
                      value: activite,
                      child: Text(activite.libelle),
                    ),
                  )
                  .toList(),
              validator: (valeur) =>
                  valeur == null ? 'Sélectionnez une activité.' : null,
              onChanged: (valeur) {
                if (valeur != null) setState(() => _activite = valeur);
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _choisirDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Date : ${_dateLongue(_date)}'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dureeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Durée (minutes) *',
                border: OutlineInputBorder(),
              ),
              validator: _validerDuree,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _caloriesController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Calories',
                border: OutlineInputBorder(),
              ),
              validator: _validerCalories,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<Intensite>(
              initialValue: _intensite,
              decoration: const InputDecoration(
                labelText: 'Intensité',
                border: OutlineInputBorder(),
              ),
              items: Intensite.values
                  .map(
                    (intensite) => DropdownMenuItem(
                      value: intensite,
                      child: Text(intensite.libelle),
                    ),
                  )
                  .toList(),
              onChanged: (valeur) {
                if (valeur != null) setState(() => _intensite = valeur);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _lieuController,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Lieu',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesController,
              minLines: 3,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Notes',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 12),
              Text(
                _erreur!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton(
              onPressed: _enregistrement ? null : _sauvegarder,
              child: _enregistrement
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _choisirDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null && mounted) {
      setState(() => _date = date);
    }
  }

  String? _validerDuree(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) {
      return 'Indiquez la durée de la séance.';
    }
    final duree = int.tryParse(valeur.trim());
    if (duree == null || duree <= 0) {
      return 'La durée doit être strictement positive.';
    }
    return null;
  }

  String? _validerCalories(String? valeur) {
    if (valeur == null || valeur.trim().isEmpty) return null;
    final calories = int.tryParse(valeur.trim());
    if (calories == null || calories < 0) {
      return 'Les calories doivent être positives.';
    }
    return null;
  }

  Future<void> _sauvegarder() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _enregistrement = true;
      _erreur = null;
    });

    final maintenant = DateTime.now();
    final initiale = widget.initiale;
    final seance = SeanceSportive(
      id: initiale?.id,
      activite: _activite,
      date: _date,
      dureeMinutes: int.parse(_dureeController.text.trim()),
      calories: int.tryParse(_caloriesController.text.trim()) ?? 0,
      intensite: _intensite,
      lieu: _lieuController.text.trim(),
      notes: _notesController.text.trim(),
      dateCreation: initiale?.dateCreation ?? maintenant,
      dateModification: maintenant,
    );

    try {
      await widget.controller.enregistrer(seance);
      if (mounted) Navigator.of(context).pop();
    } catch (erreur) {
      if (!mounted) return;
      setState(() {
        _erreur = 'Enregistrement impossible : $erreur';
        _enregistrement = false;
      });
    }
  }

  String _dateLongue(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/'
      '${date.month.toString().padLeft(2, '0')}/${date.year}';
}
