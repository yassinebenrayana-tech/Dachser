import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/dossier_model.dart';
import '../../../data/repositories/dossier_repository.dart';
import 'dossier_event.dart';
import 'dossier_state.dart';

class DossierBloc extends Bloc<DossierEvent, DossierState> {
  final DossierRepository _repository;

  DossierBloc(this._repository) : super(const DossierState()) {
    on<LoadDossiers>(_onLoadDossiers);
    on<LoadDossierById>(_onLoadDossierById);
    on<CreateDossier>(_onCreateDossier);
    on<UpdateDossier>(_onUpdateDossier);
    on<DeleteDossier>(_onDeleteDossier);
    on<SearchDossiers>(_onSearchDossiers);
    on<FilterDossiers>(_onFilterDossiers);
  }

  Future<void> _onLoadDossiers(LoadDossiers event, Emitter<DossierState> emit) async {
    emit(state.copyWith(status: DossierStateStatus.loading));
    try {
      final dossiers = await _repository.getDossiers();
      emit(state.copyWith(
        status: DossierStateStatus.loaded,
        dossiers: dossiers,
        filteredDossiers: dossiers,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DossierStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onLoadDossierById(LoadDossierById event, Emitter<DossierState> emit) async {
    emit(state.copyWith(status: DossierStateStatus.loading));
    try {
      final dossier = await _repository.getDossierById(event.id);
      emit(state.copyWith(
        status: DossierStateStatus.loaded,
        selectedDossier: dossier,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DossierStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onCreateDossier(CreateDossier event, Emitter<DossierState> emit) async {
    emit(state.copyWith(status: DossierStateStatus.loading));
    try {
      final newDossier = await _repository.createDossier(event.dossier);
      final updatedList = [...state.dossiers, newDossier];
      emit(state.copyWith(
        status: DossierStateStatus.loaded,
        dossiers: updatedList,
        filteredDossiers: _applyFilters(updatedList, state.searchQuery, state.filterStatus, state.filterType),
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DossierStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateDossier(UpdateDossier event, Emitter<DossierState> emit) async {
    emit(state.copyWith(status: DossierStateStatus.loading));
    try {
      final updatedDossier = await _repository.updateDossier(event.dossier);
      final updatedList = state.dossiers.map((d) => d.id == updatedDossier.id ? updatedDossier : d).toList();
      emit(state.copyWith(
        status: DossierStateStatus.loaded,
        dossiers: updatedList,
        filteredDossiers: _applyFilters(updatedList, state.searchQuery, state.filterStatus, state.filterType),
        selectedDossier: updatedDossier,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DossierStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onDeleteDossier(DeleteDossier event, Emitter<DossierState> emit) async {
    emit(state.copyWith(status: DossierStateStatus.loading));
    try {
      await _repository.deleteDossier(event.id);
      final updatedList = state.dossiers.where((d) => d.id != event.id).toList();
      emit(state.copyWith(
        status: DossierStateStatus.loaded,
        dossiers: updatedList,
        filteredDossiers: _applyFilters(updatedList, state.searchQuery, state.filterStatus, state.filterType),
        clearSelectedDossier: true,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: DossierStateStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  void _onSearchDossiers(SearchDossiers event, Emitter<DossierState> emit) {
    emit(state.copyWith(
      searchQuery: event.query,
      filteredDossiers: _applyFilters(state.dossiers, event.query, state.filterStatus, state.filterType),
    ));
  }

  void _onFilterDossiers(FilterDossiers event, Emitter<DossierState> emit) {
    emit(state.copyWith(
      filterStatus: event.status,
      filterType: event.type,
      filteredDossiers: _applyFilters(state.dossiers, state.searchQuery, event.status, event.type),
    ));
  }

  List<Dossier> _applyFilters(List<Dossier> dossiers, String query, DossierStatus? status, DossierType? type) {
    return dossiers.where((d) {
      final matchesQuery = query.isEmpty ||
          d.numero.toLowerCase().contains(query.toLowerCase()) ||
          d.client.toLowerCase().contains(query.toLowerCase());
      final matchesStatus = status == null || d.status == status;
      final matchesType = type == null || d.type == type;
      return matchesQuery && matchesStatus && matchesType;
    }).toList();
  }
}
