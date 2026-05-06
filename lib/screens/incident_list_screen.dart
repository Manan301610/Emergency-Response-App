
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/incident_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/incident_card.dart';
import 'incident_detail_screen.dart';

class IncidentListScreen extends StatelessWidget {
  const IncidentListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('All Incidents'),
        actions: [
          Consumer<IncidentProvider>(
            builder: (_, provider, __) {
              return provider.unsyncedCount > 0
                  ? IconButton(
                      icon: Badge(
                        label: Text('${provider.unsyncedCount}'),
                        backgroundColor: AppTheme.warning,
                        child: const Icon(Icons.sync_rounded),
                      ),
                      tooltip: 'Sync offline incidents',
                      onPressed: () async {
                        await provider.syncOfflineIncidents();
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Incidents synced successfully!'),
                              backgroundColor: AppTheme.success,
                            ),
                          );
                        }
                      },
                    )
                  : const SizedBox.shrink();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),

      body: Consumer<IncidentProvider>(
        builder: (context, provider, _) {
          final incidents = provider.filteredIncidents;

          if (incidents.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inbox_rounded,
                    color: AppTheme.textSecond.withOpacity(0.4),
                    size: 80,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No incidents found',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.textSecond,
                        ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tap the red REPORT button to log a new incident',
                    style: TextStyle(color: AppTheme.textSecond, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              _StatsBar(provider: provider),

              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: incidents.length,
                  itemBuilder: (context, index) {
                    final incident = incidents[index];

                    return Dismissible(
                      key: Key(incident.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 24),
                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.critical.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppTheme.critical.withOpacity(0.3),
                          ),
                        ),
                        child: const Icon(
                          Icons.delete_rounded,
                          color: AppTheme.critical,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await _confirmDelete(context);
                      },
                      onDismissed: (_) {
                        provider.deleteIncident(incident.id);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Incident ${incident.id} deleted'),
                            backgroundColor: AppTheme.critical,
                          ),
                        );
                      },
                      child: IncidentCard(
                        incident: incident,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) =>
                                  IncidentDetailScreen(incidentId: incident.id),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Delete Incident?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text(
          'This action cannot be undone.',
          style: TextStyle(color: AppTheme.textSecond),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                const Text('Cancel', style: TextStyle(color: AppTheme.textSecond)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.critical),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

class _StatsBar extends StatelessWidget {
  final IncidentProvider provider;

  const _StatsBar({required this.provider});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat('Total', '${provider.totalIncidents}', AppTheme.info),
          _divider(),
          _stat('Active', '${provider.activeIncidents}', AppTheme.warning),
          _divider(),
          _stat('Resolved', '${provider.resolvedIncidents}', AppTheme.success),
          _divider(),
          _stat('Critical', '${provider.criticalIncidents}', AppTheme.critical),
        ],
      ),
    );
  }

  Widget _stat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label,
            style:
                const TextStyle(color: AppTheme.textSecond, fontSize: 10)),
      ],
    );
  }

  Widget _divider() => Container(
        height: 28,
        width: 1,
        color: const Color(0xFF2C3E50),
      );
}
