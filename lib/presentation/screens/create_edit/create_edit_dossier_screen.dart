import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/dossier/dossier_bloc.dart';
import '../../blocs/dossier/dossier_event.dart';
import '../../blocs/dossier/dossier_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/dossier_model.dart';

class CreateEditDossierScreen extends StatefulWidget {
  final String? dossierId;

  const CreateEditDossierScreen({super.key, this.dossierId});

  @override
  State<CreateEditDossierScreen> createState() => _CreateEditDossierScreenState();
}

class _CreateEditDossierScreenState extends State<CreateEditDossierScreen> {
  final _formKey = GlobalKey<FormState>();
  final _numeroController = TextEditingController();
  final _clientController = TextEditingController();
  final _origineController = TextEditingController();
  final _destinationController = TextEditingController();
  final _transporteurController = TextEditingController();

  DossierType _selectedType = DossierType.export_;
  DossierStatus _selectedStatus = DossierStatus.enCours;
  DateTime? _datePrevue;

  bool get isEditing => widget.dossierId != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      context.read<DossierBloc>().add(LoadDossierById(widget.dossierId!));
    }
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _clientController.dispose();
    _origineController.dispose();
    _destinationController.dispose();
    _transporteurController.dispose();
    super.dispose();
  }

  void _populateFields(Dossier dossier) {
    _numeroController.text = dossier.numero;
    _clientController.text = dossier.client;
    _origineController.text = dossier.origine;
    _destinationController.text = dossier.destination;
    _transporteurController.text = dossier.transporteur;
    _selectedType = dossier.type;
    _selectedStatus = dossier.status;
    _datePrevue = dossier.datePrevue;
  }

  void _onSave(DossierState state) {
    if (_formKey.currentState!.validate()) {
      final dossier = Dossier(
        id: widget.dossierId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        numero: _numeroController.text,
        type: _selectedType,
        client: _clientController.text,
        status: _selectedStatus,
        origine: _origineController.text,
        destination: _destinationController.text,
        transporteur: _transporteurController.text,
        dateCreation: isEditing ? (state.selectedDossier?.dateCreation ?? DateTime.now()) : DateTime.now(),
        dateMiseAJour: DateTime.now(),
        datePrevue: _datePrevue,
        documents: isEditing ? state.selectedDossier?.documents ?? [] : [],
      );

      if (isEditing) {
        context.read<DossierBloc>().add(UpdateDossier(dossier));
      } else {
        context.read<DossierBloc>().add(CreateDossier(dossier));
      }

      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DossierBloc, DossierState>(
      builder: (context, state) {
        if (isEditing && state.selectedDossier != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _populateFields(state.selectedDossier!);
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(isEditing ? 'Modifier le dossier' : 'Nouveau dossier'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Informations du dossier',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _numeroController,
                            decoration: const InputDecoration(
                              labelText: 'N° Dossier',
                              prefixIcon: Icon(Icons.tag),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer le numéro du dossier';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _clientController,
                            decoration: const InputDecoration(
                              labelText: 'Client',
                              prefixIcon: Icon(Icons.business),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer le client';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<DossierType>(
                            value: _selectedType,
                            decoration: const InputDecoration(
                              labelText: 'Type',
                              prefixIcon: Icon(Icons.swap_horiz),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: DossierType.import_,
                                child: Text('Import'),
                              ),
                              DropdownMenuItem(
                                value: DossierType.export_,
                                child: Text('Export'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedType = value;
                                });
                              }
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<DossierStatus>(
                            value: _selectedStatus,
                            decoration: const InputDecoration(
                              labelText: 'Statut',
                              prefixIcon: Icon(Icons.flag),
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: DossierStatus.enCours,
                                child: Text('En cours'),
                              ),
                              DropdownMenuItem(
                                value: DossierStatus.enRetard,
                                child: Text('En retard'),
                              ),
                              DropdownMenuItem(
                                value: DossierStatus.termine,
                                child: Text('Terminé'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() {
                                  _selectedStatus = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Logistique',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _origineController,
                            decoration: const InputDecoration(
                              labelText: 'Origine',
                              prefixIcon: Icon(Icons.location_on_outlined),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer l\'origine';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _destinationController,
                            decoration: const InputDecoration(
                              labelText: 'Destination',
                              prefixIcon: Icon(Icons.location_on),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer la destination';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _transporteurController,
                            decoration: const InputDecoration(
                              labelText: 'Transporteur',
                              prefixIcon: Icon(Icons.local_shipping),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Veuillez entrer le transporteur';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Dates',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const Icon(Icons.calendar_today),
                            title: Text(
                              _datePrevue != null
                                  ? 'Date prévue: ${_formatDate(_datePrevue!)}'
                                  : 'Sélectionner une date prévue',
                            ),
                            trailing: _datePrevue != null
                                ? IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      setState(() {
                                        _datePrevue = null;
                                      });
                                    },
                                  )
                                : null,
                            onTap: () async {
                              final date = await showDatePicker(
                                context: context,
                                initialDate: _datePrevue ?? DateTime.now(),
                                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                lastDate: DateTime.now().add(const Duration(days: 365)),
                              );
                              if (date != null) {
                                setState(() {
                                  _datePrevue = date;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _onSave(state),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(
                        isEditing ? 'Mettre à jour' : 'Créer le dossier',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}
