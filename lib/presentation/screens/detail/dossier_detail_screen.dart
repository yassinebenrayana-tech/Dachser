import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/dossier/dossier_bloc.dart';
import '../../blocs/dossier/dossier_event.dart';
import '../../blocs/dossier/dossier_state.dart';
import '../../../core/theme/app_theme.dart';
import '../../../data/models/dossier_model.dart';

class DossierDetailScreen extends StatefulWidget {
  final String dossierId;

  const DossierDetailScreen({super.key, required this.dossierId});

  @override
  State<DossierDetailScreen> createState() => _DossierDetailScreenState();
}

class _DossierDetailScreenState extends State<DossierDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    context.read<DossierBloc>().add(LoadDossierById(widget.dossierId));
  }

  @override
  void dispose() {
    _tabController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DossierBloc, DossierState>(
      builder: (context, state) {
        final dossier = state.selectedDossier;

        if (state.status == DossierStateStatus.loading || dossier == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Chargement...')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text(dossier.numero),
            bottom: TabBar(
              controller: _tabController,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: AppTheme.alertYellow,
              tabs: const [
                Tab(text: 'Résumé'),
                Tab(text: 'Documents'),
                Tab(text: 'Messages'),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => Navigator.of(context).pushNamed('/edit-dossier/${dossier.id}'),
              ),
            ],
          ),
          body: TabBarView(
            controller: _tabController,
            children: [
              _ResumeTab(dossier: dossier),
              _DocumentsTab(dossier: dossier),
              _MessagesTab(dossier: dossier, messageController: _messageController),
            ],
          ),
        );
      },
    );
  }
}

class _ResumeTab extends StatelessWidget {
  final Dossier dossier;

  const _ResumeTab({required this.dossier});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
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
                    'Informations générales',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _InfoRow(label: 'N° Dossier', value: dossier.numero),
                  _InfoRow(label: 'Client', value: dossier.client),
                  _InfoRow(
                    label: 'Type',
                    value: dossier.type == DossierType.import_ ? 'Import' : 'Export',
                  ),
                  _InfoRow(
                    label: 'Statut',
                    value: _getStatusLabel(dossier.status),
                    valueColor: _getStatusColor(dossier.status),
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
                  _InfoRow(label: 'Origine', value: dossier.origine),
                  _InfoRow(label: 'Destination', value: dossier.destination),
                  _InfoRow(label: 'Transporteur', value: dossier.transporteur),
                  if (dossier.datePrevue != null)
                    _InfoRow(
                      label: 'Date prévue',
                      value: _formatDate(dossier.datePrevue!),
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
                  _InfoRow(label: 'Création', value: _formatDate(dossier.dateCreation)),
                  _InfoRow(label: 'Mise à jour', value: _formatDate(dossier.dateMiseAJour)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getStatusLabel(DossierStatus status) {
    switch (status) {
      case DossierStatus.enCours:
        return 'En cours';
      case DossierStatus.enRetard:
        return 'En retard';
      case DossierStatus.termine:
        return 'Terminé';
    }
  }

  Color _getStatusColor(DossierStatus status) {
    switch (status) {
      case DossierStatus.enCours:
        return AppTheme.primaryColor;
      case DossierStatus.enRetard:
        return AppTheme.warningOrange;
      case DossierStatus.termine:
        return AppTheme.successGreen;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: valueColor ?? AppTheme.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DocumentsTab extends StatelessWidget {
  final Dossier dossier;

  const _DocumentsTab({required this.dossier});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: dossier.documents.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.insert_drive_file_outlined,
                        size: 64,
                        color: AppTheme.textSecondary.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun document',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: dossier.documents.length,
                  itemBuilder: (context, index) {
                    return _DocumentItem(document: dossier.documents[index]);
                  },
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showAddDocumentDialog(context),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un document'),
            ),
          ),
        ),
      ],
    );
  }

  void _showAddDocumentDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ajouter un document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Prendre une photo'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.insert_drive_file),
              title: const Text('Sélectionner un fichier'),
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DocumentItem extends StatelessWidget {
  final Document document;

  const _DocumentItem({required this.document});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(Icons.description, color: AppTheme.primaryColor),
        ),
        title: Text(document.type),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(document.nomFichier),
            Text(
              'Ajouté par ${document.utilisateur} le ${_formatDate(document.dateAjout)}',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.visibility_outlined),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.download),
              onPressed: () {},
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }
}

class _MessagesTab extends StatefulWidget {
  final Dossier dossier;
  final TextEditingController messageController;

  const _MessagesTab({
    required this.dossier,
    required this.messageController,
  });

  @override
  State<_MessagesTab> createState() => _MessagesTabState();
}

class _MessagesTabState extends State<_MessagesTab> {
  final List<Message> _messages = [
    Message(
      id: '1',
      contenu: 'Le dossier est prêt pour expedition.',
      utilisateur: 'Jean Dupont',
      dateEnvoi: DateTime.now().subtract(const Duration(days: 1)),
    ),
    Message(
      id: '2',
      contenu: 'Document POD reçu, merci.',
      utilisateur: 'Marie Martin',
      dateEnvoi: DateTime.now().subtract(const Duration(hours: 5)),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: _messages.length,
            itemBuilder: (context, index) {
              return _MessageBubble(message: _messages[index]);
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 4,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: widget.messageController,
                  decoration: InputDecoration(
                    hintText: 'Ajouter un message...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.send),
                color: AppTheme.primaryColor,
                onPressed: () {
                  if (widget.messageController.text.isNotEmpty) {
                    setState(() {
                      _messages.add(Message(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        contenu: widget.messageController.text,
                        utilisateur: 'Vous',
                        dateEnvoi: DateTime.now(),
                      ));
                      widget.messageController.clear();
                    });
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final Message message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isCurrentUser = message.utilisateur == 'Vous';

    return Align(
      alignment: isCurrentUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7,
        ),
        decoration: BoxDecoration(
          color: isCurrentUser
              ? AppTheme.primaryColor
              : AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.utilisateur,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 12,
                color: isCurrentUser ? Colors.white70 : AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              message.contenu,
              style: TextStyle(
                color: isCurrentUser ? Colors.white : AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              _formatTime(message.dateEnvoi),
              style: TextStyle(
                fontSize: 10,
                color: isCurrentUser ? Colors.white60 : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
