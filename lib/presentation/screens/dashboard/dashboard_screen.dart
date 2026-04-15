import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/dossier/dossier_bloc.dart';
import '../../blocs/dossier/dossier_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/dossier_model.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => Navigator.of(context).pushNamed('/alertes'),
          ),
        ],
      ),
      body: BlocBuilder<DossierBloc, DossierState>(
        builder: (context, state) {
          if (state.status == DossierStateStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          final dossiersEnRetard = state.dossiers.where((d) => d.status == DossierStatus.enRetard).toList();
          final dossiersManquants = state.dossiers.where((d) => d.documents.isEmpty).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatusCards(context, state),
                const SizedBox(height: 24),
                if (dossiersEnRetard.isNotEmpty) ...[
                  _buildSectionTitle('Dossiers en retard'),
                  const SizedBox(height: 8),
                  _buildDossiersList(context, dossiersEnRetard),
                  const SizedBox(height: 24),
                ],
                if (dossiersManquants.isNotEmpty) ...[
                  _buildSectionTitle('Documents manquants'),
                  const SizedBox(height: 8),
                  _buildDossiersList(context, dossiersManquants),
                ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/create-dossier'),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau Dossier'),
      ),
    );
  }

  Widget _buildStatusCards(BuildContext context, DossierState state) {
    return Row(
      children: [
        Expanded(
          child: _StatusCard(
            title: 'En cours',
            count: state.enCoursCount,
            color: AppTheme.primaryColor,
            icon: Icons.play_circle_outline,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusCard(
            title: 'En retard',
            count: state.enRetardCount,
            color: AppTheme.warningOrange,
            icon: Icons.warning_amber_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatusCard(
            title: 'Terminés',
            count: state.termineCount,
            color: AppTheme.successGreen,
            icon: Icons.check_circle_outline,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppTheme.textPrimary,
      ),
    );
  }

  Widget _buildDossiersList(BuildContext context, List<Dossier> dossiers) {
    return Column(
      children: dossiers.map((dossier) => _DossierQuickCard(dossier: dossier)).toList(),
    );
  }
}

class _StatusCard extends StatelessWidget {
  final String title;
  final int count;
  final Color color;
  final IconData icon;

  const _StatusCard({
    required this.title,
    required this.count,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DossierQuickCard extends StatelessWidget {
  final Dossier dossier;

  const _DossierQuickCard({required this.dossier});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: dossier.type == DossierType.import_
                ? AppTheme.primaryColor.withValues(alpha: 0.1)
                : AppTheme.successGreen.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            dossier.type == DossierType.import_ ? Icons.arrow_downward : Icons.arrow_upward,
            color: dossier.type == DossierType.import_ ? AppTheme.primaryColor : AppTheme.successGreen,
          ),
        ),
        title: Text(
          dossier.numero,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(dossier.client),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).pushNamed('/dossier/${dossier.id}'),
      ),
    );
  }
}
