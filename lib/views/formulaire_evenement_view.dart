import 'package:flutter/material.dart';
import '../models/evenement.dart';
import '../viewmodels/evenement_viewmodel.dart';
import '../repositories/image_repository.dart';

class FormulaireEvenementView extends StatefulWidget {
  final String organisateurId;
  final Evenement? evenement;
  const FormulaireEvenementView(
      {super.key, required this.organisateurId, this.evenement});

  @override
  State<FormulaireEvenementView> createState() => _FormulaireState();
}

class _FormulaireState extends State<FormulaireEvenementView> {
  final _formKey = GlobalKey<FormState>();
  final _vm = EvenementViewModel();
  late final _titre = TextEditingController(text: widget.evenement?.titre);
  late final _description =
      TextEditingController(text: widget.evenement?.description);
  late final _lieu = TextEditingController(text: widget.evenement?.lieu);
  late final _places =
      TextEditingController(text: widget.evenement?.places.toString());
  late String _categorie = widget.evenement?.categorie ?? 'Atelier';
  late DateTime? _date = widget.evenement?.date;
  bool _chargement = false;
  late String? _imageUrl = widget.evenement?.imageUrl;

  @override
  void dispose() {
    for (final c in [_titre, _description, _lieu, _places]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _choisirDate() async {
    final maintenant = DateTime.now();
    final jour = await showDatePicker(
        context: context,
        firstDate: maintenant,
        lastDate: DateTime(maintenant.year + 2));
    if (jour == null || !mounted) return;
    final heure = await showTimePicker(
        context: context, initialTime: TimeOfDay.now());
    if (heure == null || !mounted) return;
    setState(() => _date = DateTime(
        jour.year, jour.month, jour.day, heure.hour, heure.minute));
  }

  void _message(String texte) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(texte)));

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    if (_date == null) return _message('Choisis une date.');
    if (_date!.isBefore(DateTime.now())) {
      return _message('La date est déjà passée.');
    }
    setState(() => _chargement = true);
    final erreur = await _vm.enregistrer(Evenement(
      id: widget.evenement?.id ?? '',
      titre: _titre.text.trim(),
      description: _description.text.trim(),
      categorie: _categorie,
      date: _date!,
      lieu: _lieu.text.trim(),
      places: int.parse(_places.text),
      nbInscrits: widget.evenement?.nbInscrits ?? 0,
      imageUrl: _imageUrl,
      organisateurId: widget.organisateurId,
    ));
    if (!mounted) return;
    setState(() => _chargement = false);
    if (erreur != null) return _message(erreur);
    Navigator.pop(context);
  }

  Widget _champ(TextEditingController c, String label) => TextFormField(
        controller: c,
        decoration: InputDecoration(labelText: label),
        validator: (v) => v!.trim().isEmpty ? 'Champ obligatoire' : null,
      );

  @override
  Widget build(BuildContext context) {
    final inscrits = widget.evenement?.nbInscrits ?? 0;
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.evenement == null
              ? 'Nouvel événement'
              : 'Modifier')),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (_imageUrl != null) Image.network(_imageUrl!, height: 150),
TextButton(
  onPressed: () async {
    try {
      final url = await CloudinaryImageRepository().choisirEtEnvoyer();
      if (url != null && mounted) setState(() => _imageUrl = url);
    } catch (_) {
      if (mounted) _message('Envoi de l\'image impossible.');
    }
  },
  child: const Text('Ajouter une image'),
),
              _champ(_titre, 'Titre'),
              _champ(_description, 'Description'),
              _champ(_lieu, 'Lieu'),
              TextFormField(
                controller: _places,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Places'),
                validator: (v) {
                  final n = int.tryParse(v!);
                  if (n == null || n < 1) return 'Au moins 1 place.';
                  if (n < inscrits) return 'Déjà $inscrits inscrits.';
                  return null;
                },
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final c in ['Atelier', 'Conférence', 'Tournoi'])
                    ChoiceChip(
                      label: Text(c),
                      selected: _categorie == c,
                      onSelected: (_) => setState(() => _categorie = c),
                    ),
                ],
              ),
              TextButton(
                onPressed: _choisirDate,
                child: Text(_date == null
                    ? 'Choisir la date et l\'heure'
                    : '${_date!.day}/${_date!.month}/${_date!.year} à ${TimeOfDay.fromDateTime(_date!).format(context)}'),
              ),
              _chargement
                  ? const CircularProgressIndicator()
                  : FilledButton(
                      onPressed: _valider, child: const Text('Publier')),
            ],
          ),
        ),
      ),
    );
  }
}