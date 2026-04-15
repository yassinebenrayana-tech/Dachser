import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import '../../blocs/dossier/dossier_bloc.dart';
import '../../blocs/dossier/dossier_event.dart';
import '../../blocs/dossier/dossier_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/dossier_model.dart';

class DossiersListScreen extends StatefulWidget {
  const DossiersListScreen({super.key});

  @override
  State<DossiersListScreen> createState() => _DossiersListScreenState();
}

class _DossiersListScreenState extends State<DossiersListScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes Dossiers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un dossier...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          context.read<DossierBloc>().add(const SearchDossiers(''));
                        },
                      )
                    : null,
              ),
              onChanged: (value) {
                context.read<DossierBloc>().add(SearchDossiers(value));
              },
            ),
          ),
          Expanded(
            child: BlocBuilder<DossierBloc, DossierState>(
              builder: (context, state) {
                if (state.status == DossierStateStatus.loading) {
                  return _buildShimmerList();
                }

                if (state.filteredDossiers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 64,
                          color: AppTheme.textSecondary.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Aucun dossier trouvé',
                          style: TextStyle(
                            fontSize: 16,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: state.filteredDossiers.length,
                  itemBuilder: (context, index) {
                    return _DossierListItem(dossier: state.filteredDossiers[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).pushNamed('/create-dossier'),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildShimmerList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Container(
              height: 80,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        );
      },
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (bottomSheetContext) {
        return BlocBuilder<DossierBloc, DossierState>(
          bloc: context.read<DossierBloc>(),
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Filtrer par',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Statut',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _FilterChip(
                        label: 'Tous',
                        selected: state.filterStatus == null,
                        onSelected: () {
                          context.read<DossierBloc>().add(const FilterDossiers());
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                      _FilterChip(
                        label: 'En cours',
                        selected: state.filterStatus == DossierStatus.enCours,
                        color: AppTheme.primaryColor,
                        onSelected: () {
                          context.read<DossierBloc>().add(const FilterDossiers(status: DossierStatus.enCours));
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                      _FilterChip(
                        label: 'En retard',
                        selected: state.filterStatus == DossierStatus.enRetard,
                        color: AppTheme.warningOrange,
                        onSelected: () {
                          context.read<DossierBloc>().add(const FilterDossiers(status: DossierStatus.enRetard));
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                      _FilterChip(
                        label: 'Terminé',
                        selected: state.filterStatus == DossierStatus.termine,
                        color: AppTheme.successGreen,
                        onSelected: () {
                          context.read<DossierBloc>().add(const FilterDossiers(status: DossierStatus.termine));
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Type',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      _FilterChip(
                        label: 'Tous',
                        selected: state.filterType == null,
                        onSelected: () {
                          context.read<DossierBloc>().add(FilterDossiers(status: state.filterStatus));
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                      _FilterChip(
                        label: 'Import',
                        selected: state.filterType == DossierType.import_,
                        color: AppTheme.primaryColor,
                        onSelected: () {
                          context.read<DossierBloc>().add(FilterDossiers(
                                status: state.filterStatus,
                                type: DossierType.import_,
                              ));
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                      _FilterChip(
                        label: 'Export',
                        selected: state.filterType == DossierType.export_,
                        color: AppTheme.successGreen,
                        onSelected: () {
                          context.read<DossierBloc>().add(FilterDossiers(
                                status: state.filterStatus,
                                type: DossierType.export_,
                              ));
                          Navigator.pop(bottomSheetContext);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color? color;
  final VoidCallback onSelected;

  const _FilterChip({
    required this.label,
    required this.selected,
    this.color,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: selected,
      selectedColor: (color ?? AppTheme.primaryColor).withValues(alpha: 0.2),
      checkmarkColor: color ?? AppTheme.primaryColor,
      onSelected: (_) => onSelected(),
    );
  }
}

class _DossierListItem extends StatelessWidget {
  final Dossier dossier;

  const _DossierListItem({required this.dossier});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed('/dossier/${dossier.id}'),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    dossier.numero,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  _StatusBadge(status: dossier.status),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    dossier.type == DossierType.import_ ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 16,
                    color: dossier.type == DossierType.import_ ? AppTheme.primaryColor : AppTheme.successGreen,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    dossier.type == DossierType.import_ ? 'Import' : 'Export',
                    style: TextStyle(
                      color: dossier.type == DossierType.import_ ? AppTheme.primaryColor : AppTheme.successGreen,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(Icons.person_outline, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      dossier.client,
                      style: TextStyle(color: AppTheme.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.update, size: 14, color: AppTheme.textSecondary),
                  const SizedBox(width: 4),
                  Text(
                    'Mis à jour: ${_formatDate(dossier.dateMiseAJour)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final DossierStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case DossierStatus.enCours:
        color = AppTheme.primaryColor;
        label = 'En cours';
        break;
      case DossierStatus.enRetard:
        color = AppTheme.warningOrange;
        label = 'En retard';
        break;
      case DossierStatus.termine:
        color = AppTheme.successGreen;
        label = 'Terminé';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
