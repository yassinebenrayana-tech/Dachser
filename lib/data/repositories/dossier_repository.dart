import '../models/dossier_model.dart';
import '../services/api_service.dart';

class DossierRepository {
  final ApiService _apiService;

  DossierRepository(this._apiService);

  Future<List<Dossier>> getDossiers() async {
    try {
      final response = await _apiService.getDossiers();
      final List<dynamic> data = response.data;
      return data.map((json) => _dossierFromJson(json)).toList();
    } catch (e) {
      return _getMockDossiers();
    }
  }

  Future<Dossier> getDossierById(String id) async {
    try {
      final response = await _apiService.getDossierById(id);
      return _dossierFromJson(response.data);
    } catch (e) {
      return _getMockDossiers().firstWhere((d) => d.id == id);
    }
  }

  Future<Dossier> createDossier(Dossier dossier) async {
    try {
      final response = await _apiService.createDossier(_dossierToJson(dossier));
      return _dossierFromJson(response.data);
    } catch (e) {
      return dossier;
    }
  }

  Future<Dossier> updateDossier(Dossier dossier) async {
    try {
      final response = await _apiService.updateDossier(dossier.id, _dossierToJson(dossier));
      return _dossierFromJson(response.data);
    } catch (e) {
      return dossier;
    }
  }

  Future<void> deleteDossier(String id) async {
    try {
      await _apiService.deleteDossier(id);
    } catch (e) {
      // Silent fail for mock
    }
  }

  Dossier _dossierFromJson(Map<String, dynamic> json) {
    return Dossier(
      id: json['id'] ?? '',
      numero: json['numero'] ?? '',
      type: json['type'] == 'import' ? DossierType.import_ : DossierType.export_,
      client: json['client'] ?? '',
      status: _parseStatus(json['status']),
      origine: json['origine'] ?? '',
      destination: json['destination'] ?? '',
      transporteur: json['transporteur'] ?? '',
      dateCreation: DateTime.tryParse(json['date_creation'] ?? '') ?? DateTime.now(),
      dateMiseAJour: DateTime.tryParse(json['date_mise_a_jour'] ?? '') ?? DateTime.now(),
      datePrevue: json['date_prevue'] != null ? DateTime.tryParse(json['date_prevue']) : null,
      documents: (json['documents'] as List<dynamic>?)
              ?.map((d) => Document(
                    id: d['id'] ?? '',
                    type: d['type'] ?? '',
                    nomFichier: d['nom_fichier'] ?? '',
                    dateAjout: DateTime.tryParse(d['date_ajout'] ?? '') ?? DateTime.now(),
                    utilisateur: d['utilisateur'] ?? '',
                    url: d['url'] ?? '',
                  ))
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> _dossierToJson(Dossier dossier) {
    return {
      'numero': dossier.numero,
      'type': dossier.type == DossierType.import_ ? 'import' : 'export',
      'client': dossier.client,
      'status': _statusToString(dossier.status),
      'origine': dossier.origine,
      'destination': dossier.destination,
      'transporteur': dossier.transporteur,
      'date_prevue': dossier.datePrevue?.toIso8601String(),
    };
  }

  DossierStatus _parseStatus(String? status) {
    switch (status) {
      case 'en_cours':
        return DossierStatus.enCours;
      case 'en_retard':
        return DossierStatus.enRetard;
      case 'termine':
        return DossierStatus.termine;
      default:
        return DossierStatus.enCours;
    }
  }

  String _statusToString(DossierStatus status) {
    switch (status) {
      case DossierStatus.enCours:
        return 'en_cours';
      case DossierStatus.enRetard:
        return 'en_retard';
      case DossierStatus.termine:
        return 'termine';
    }
  }

  List<Dossier> _getMockDossiers() {
    return [
      Dossier(
        id: '1',
        numero: 'EXP-2024-001',
        type: DossierType.export_,
        client: 'Société ABC',
        status: DossierStatus.enCours,
        origine: 'Lyon, France',
        destination: 'Hambourg, Allemagne',
        transporteur: 'Dachser Express',
        dateCreation: DateTime.now().subtract(const Duration(days: 5)),
        dateMiseAJour: DateTime.now().subtract(const Duration(hours: 2)),
        datePrevue: DateTime.now().add(const Duration(days: 3)),
        documents: [
          Document(
            id: 'd1',
            type: 'POD',
            nomFichier: 'pod_exp_001.pdf',
            dateAjout: DateTime.now().subtract(const Duration(days: 2)),
            utilisateur: 'Jean Dupont',
            url: '/documents/pod_exp_001.pdf',
          ),
        ],
      ),
      Dossier(
        id: '2',
        numero: 'IMP-2024-002',
        type: DossierType.import_,
        client: 'Société XYZ',
        status: DossierStatus.enRetard,
        origine: 'Shanghai, Chine',
        destination: 'Paris, France',
        transporteur: 'Dachser Maritime',
        dateCreation: DateTime.now().subtract(const Duration(days: 10)),
        dateMiseAJour: DateTime.now().subtract(const Duration(days: 1)),
        datePrevue: DateTime.now().subtract(const Duration(days: 2)),
        documents: const [],
      ),
      Dossier(
        id: '3',
        numero: 'EXP-2024-003',
        type: DossierType.export_,
        client: 'Société DEF',
        status: DossierStatus.termine,
        origine: 'Marseille, France',
        destination: 'Barcelone, Espagne',
        transporteur: 'Dachser Road',
        dateCreation: DateTime.now().subtract(const Duration(days: 15)),
        dateMiseAJour: DateTime.now().subtract(const Duration(days: 3)),
        documents: [
          Document(
            id: 'd2',
            type: 'TE',
            nomFichier: 'te_exp_003.pdf',
            dateAjout: DateTime.now().subtract(const Duration(days: 4)),
            utilisateur: 'Marie Martin',
            url: '/documents/te_exp_003.pdf',
          ),
          Document(
            id: 'd3',
            type: 'Manifeste',
            nomFichier: 'manifest_exp_003.pdf',
            dateAjout: DateTime.now().subtract(const Duration(days: 5)),
            utilisateur: 'Pierre Durant',
            url: '/documents/manifest_exp_003.pdf',
          ),
        ],
      ),
      Dossier(
        id: '4',
        numero: 'IMP-2024-004',
        type: DossierType.import_,
        client: 'Société GHI',
        status: DossierStatus.enCours,
        origine: 'Rotterdam, Pays-Bas',
        destination: 'Lyon, France',
        transporteur: 'Dachser Express',
        dateCreation: DateTime.now().subtract(const Duration(days: 3)),
        dateMiseAJour: DateTime.now(),
        datePrevue: DateTime.now().add(const Duration(days: 2)),
        documents: const [],
      ),
      Dossier(
        id: '5',
        numero: 'EXP-2024-005',
        type: DossierType.export_,
        client: 'Société JKL',
        status: DossierStatus.enRetard,
        origine: 'Berlin, Allemagne',
        destination: 'Milan, Italie',
        transporteur: 'Dachser Road',
        dateCreation: DateTime.now().subtract(const Duration(days: 8)),
        dateMiseAJour: DateTime.now().subtract(const Duration(hours: 12)),
        datePrevue: DateTime.now().subtract(const Duration(days: 1)),
        documents: const [],
      ),
    ];
  }
}
