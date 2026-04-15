import 'package:equatable/equatable.dart';
import '../../../data/models/dossier_model.dart';

enum DossierStateStatus { initial, loading, loaded, error }

class DossierState extends Equatable {
  final DossierStateStatus status;
  final List<Dossier> dossiers;
  final List<Dossier> filteredDossiers;
  final Dossier? selectedDossier;
  final String errorMessage;
  final String searchQuery;
  final DossierStatus? filterStatus;
  final DossierType? filterType;

  const DossierState({
    this.status = DossierStateStatus.initial,
    this.dossiers = const [],
    this.filteredDossiers = const [],
    this.selectedDossier,
    this.errorMessage = '',
    this.searchQuery = '',
    this.filterStatus,
    this.filterType,
  });

  DossierState copyWith({
    DossierStateStatus? status,
    List<Dossier>? dossiers,
    List<Dossier>? filteredDossiers,
    Dossier? selectedDossier,
    String? errorMessage,
    String? searchQuery,
    DossierStatus? filterStatus,
    DossierType? filterType,
    bool clearSelectedDossier = false,
  }) {
    return DossierState(
      status: status ?? this.status,
      dossiers: dossiers ?? this.dossiers,
      filteredDossiers: filteredDossiers ?? this.filteredDossiers,
      selectedDossier: clearSelectedDossier ? null : (selectedDossier ?? this.selectedDossier),
      errorMessage: errorMessage ?? this.errorMessage,
      searchQuery: searchQuery ?? this.searchQuery,
      filterStatus: filterStatus ?? this.filterStatus,
      filterType: filterType ?? this.filterType,
    );
  }

  int get enCoursCount => filteredDossiers.where((d) => d.status == DossierStatus.enCours).length;
  int get enRetardCount => filteredDossiers.where((d) => d.status == DossierStatus.enRetard).length;
  int get termineCount => filteredDossiers.where((d) => d.status == DossierStatus.termine).length;

  @override
  List<Object?> get props => [
        status,
        dossiers,
        filteredDossiers,
        selectedDossier,
        errorMessage,
        searchQuery,
        filterStatus,
        filterType,
      ];
}
