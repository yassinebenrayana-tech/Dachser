import 'package:equatable/equatable.dart';

enum DossierType { import_, export_ }

enum DossierStatus { enCours, enRetard, termine }

class Dossier extends Equatable {
  final String id;
  final String numero;
  final DossierType type;
  final String client;
  final DossierStatus status;
  final String origine;
  final String destination;
  final String transporteur;
  final DateTime dateCreation;
  final DateTime dateMiseAJour;
  final DateTime? datePrevue;
  final List<Document> documents;

  const Dossier({
    required this.id,
    required this.numero,
    required this.type,
    required this.client,
    required this.status,
    required this.origine,
    required this.destination,
    required this.transporteur,
    required this.dateCreation,
    required this.dateMiseAJour,
    this.datePrevue,
    this.documents = const [],
  });

  Dossier copyWith({
    String? id,
    String? numero,
    DossierType? type,
    String? client,
    DossierStatus? status,
    String? origine,
    String? destination,
    String? transporteur,
    DateTime? dateCreation,
    DateTime? dateMiseAJour,
    DateTime? datePrevue,
    List<Document>? documents,
  }) {
    return Dossier(
      id: id ?? this.id,
      numero: numero ?? this.numero,
      type: type ?? this.type,
      client: client ?? this.client,
      status: status ?? this.status,
      origine: origine ?? this.origine,
      destination: destination ?? this.destination,
      transporteur: transporteur ?? this.transporteur,
      dateCreation: dateCreation ?? this.dateCreation,
      dateMiseAJour: dateMiseAJour ?? this.dateMiseAJour,
      datePrevue: datePrevue ?? this.datePrevue,
      documents: documents ?? this.documents,
    );
  }

  @override
  List<Object?> get props => [
        id,
        numero,
        type,
        client,
        status,
        origine,
        destination,
        transporteur,
        dateCreation,
        dateMiseAJour,
        datePrevue,
        documents,
      ];
}

class Document extends Equatable {
  final String id;
  final String type;
  final String nomFichier;
  final DateTime dateAjout;
  final String utilisateur;
  final String url;

  const Document({
    required this.id,
    required this.type,
    required this.nomFichier,
    required this.dateAjout,
    required this.utilisateur,
    required this.url,
  });

  @override
  List<Object?> get props => [id, type, nomFichier, dateAjout, utilisateur, url];
}

class Message extends Equatable {
  final String id;
  final String contenu;
  final String utilisateur;
  final DateTime dateEnvoi;

  const Message({
    required this.id,
    required this.contenu,
    required this.utilisateur,
    required this.dateEnvoi,
  });

  @override
  List<Object?> get props => [id, contenu, utilisateur, dateEnvoi];
}
