import 'package:equatable/equatable.dart';
import '../../../data/models/dossier_model.dart';

abstract class DossierEvent extends Equatable {
  const DossierEvent();

  @override
  List<Object?> get props => [];
}

class LoadDossiers extends DossierEvent {}

class LoadDossierById extends DossierEvent {
  final String id;

  const LoadDossierById(this.id);

  @override
  List<Object?> get props => [id];
}

class CreateDossier extends DossierEvent {
  final Dossier dossier;

  const CreateDossier(this.dossier);

  @override
  List<Object?> get props => [dossier];
}

class UpdateDossier extends DossierEvent {
  final Dossier dossier;

  const UpdateDossier(this.dossier);

  @override
  List<Object?> get props => [dossier];
}

class DeleteDossier extends DossierEvent {
  final String id;

  const DeleteDossier(this.id);

  @override
  List<Object?> get props => [id];
}

class SearchDossiers extends DossierEvent {
  final String query;

  const SearchDossiers(this.query);

  @override
  List<Object?> get props => [query];
}

class FilterDossiers extends DossierEvent {
  final DossierStatus? status;
  final DossierType? type;

  const FilterDossiers({this.status, this.type});

  @override
  List<Object?> get props => [status, type];
}
