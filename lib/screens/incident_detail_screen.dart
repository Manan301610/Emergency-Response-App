
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/incident_model.dart';
import '../providers/admin_provider.dart';
import '../providers/incident_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/priority_badge.dart';
import '../widgets/status_chip.dart';

class IncidentDetailScreen extends StatefulWidget {
  final String incidentId;

  const IncidentDetailScreen({super.key, required this.incidentId});

  @override
  State<IncidentDetailScreen> createState() => _IncidentDetailScreenState();
}

class _IncidentDetailScreenState extends State<IncidentDetailScreen> {
  void _updateStatus(BuildContext context, String newStatus) async {
    final provider = context.read<IncidentProvider>();
    await provider.updateStatus(widget.incidentId, newStatus);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status updated to: $newStatus'),
          backgroundColor: AppTheme.statusColor(newStatus),
        ),
      );
    }
  }

  void _showAssignResponderDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Assign Responder',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            ...responders.map(
              (r) => ListTile(
                leading: const Icon(Icons.person_rounded,
                    color: AppTheme.info),
                title: Text(r,
                    style: const TextStyle(color: AppTheme.textPrimary)),
                onTap: () async {
                  final provider = context.read<IncidentProvider>();
                  await provider.assignResponder(widget.incidentId, r);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  void _showPriorityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Change Priority',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: priorityLevels.map((level) {
            final color = AppTheme.priorityColor(level);
            return ListTile(
              leading: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              title: Text(level,
                  style: TextStyle(
                      color: color, fontWeight: FontWeight.w600)),
              onTap: () async {
                final provider = context.read<IncidentProvider>();
                await provider.updatePriority(widget.incidentId, level);
                if (context.mounted) Navigator.pop(context);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<IncidentProvider>(
      builder: (context, provider, _) {
        final incident = provider.getIncidentById(widget.incidentId);

        if (incident == null) {
          return const Scaffold(
            backgroundColor: AppTheme.primaryDark,
            body: Center(
              child: Text(
                'Incident not found',
                style: TextStyle(color: AppTheme.textSecond),
              ),
            ),
          );
        }

        final priorityColor = AppTheme.priorityColor(incident.priority);
        final isAdmin = context.watch<AdminProvider>().isLoggedIn;

        return Scaffold(
          backgroundColor: AppTheme.primaryDark,
          appBar: AppBar(
            title: Text(
              incident.id,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
                color: AppTheme.accent,
              ),
            ),
            actions: [
              if (isAdmin)
                IconButton(
                  icon: const Icon(Icons.flag_rounded),
                  tooltip: 'Change Priority',
                  onPressed: () => _showPriorityDialog(context),
                ),
            ],
          ),

          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.cardBg,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: priorityColor.withOpacity(0.4),
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: priorityColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              AppTheme.categoryIcon(incident.category),
                              color: priorityColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  incident.category,
                                  style: TextStyle(
                                    color: priorityColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  incident.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          PriorityBadge(
                              priority: incident.priority, large: true),
                          const SizedBox(width: 10),
                          StatusChip(status: incident.status),
                          const Spacer(),
                          if (!incident.isSynced)
                            const Row(
                              children: [
                                Icon(Icons.cloud_off_rounded,
                                    color: AppTheme.warning, size: 14),
                                SizedBox(width: 4),
                                Text(
                                  'Offline',
                                  style: TextStyle(
                                    color: AppTheme.warning,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                _sectionTitle('Description'),
                _infoCard(
                  child: Text(
                    incident.description,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      height: 1.5,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                _sectionTitle('Incident Details'),
                _infoCard(
                  child: Column(
                    children: [
                      _detailRow(
                        Icons.location_on_rounded,
                        'Location',
                        incident.location,
                      ),
                      _divider(),
                      _detailRow(
                        Icons.access_time_rounded,
                        'Reported At',
                        DateFormat('MMM dd, yyyy • hh:mm a')
                            .format(incident.reportedAt),
                      ),
                      _divider(),
                      _detailRow(
                        Icons.person_rounded,
                        'Assigned Responder',
                        incident.assignedResponder ?? 'Not assigned yet',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                if (isAdmin) ...[
                  Row(
                    children: [
                      const Icon(Icons.admin_panel_settings_rounded,
                          color: AppTheme.accent, size: 18),
                      const SizedBox(width: 8),
                      const Text(
                        'ADMIN ACTIONS',
                        style: TextStyle(
                          color: AppTheme.accent,
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Divider(
                              color: AppTheme.accent.withOpacity(0.3))),
                    ],
                  ),
                  const SizedBox(height: 14),

                  const Text(
                    'Update Status',
                    style: TextStyle(color: AppTheme.textSecond, fontSize: 12),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: statusTypes.map((status) {
                      final isCurrentStatus = incident.status == status;
                      final color = AppTheme.statusColor(status);

                      return Expanded(
                        child: GestureDetector(
                          onTap: isCurrentStatus
                              ? null
                              : () => _updateStatus(context, status),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color: isCurrentStatus
                                  ? color.withOpacity(0.2)
                                  : AppTheme.surface,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: isCurrentStatus
                                    ? color
                                    : const Color(0xFF2C3E50),
                                width: isCurrentStatus ? 2 : 1,
                              ),
                            ),
                            child: Text(
                              status,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isCurrentStatus
                                    ? color
                                    : AppTheme.textSecond,
                                fontSize: 11,
                                fontWeight: isCurrentStatus
                                    ? FontWeight.w800
                                    : FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  OutlinedButton.icon(
                    onPressed: () =>
                        _showAssignResponderDialog(context),
                    icon: const Icon(Icons.person_add_rounded),
                    label: Text(
                      incident.assignedResponder == null
                          ? 'Assign Responder'
                          : 'Reassign Responder',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.info,
                      side: const BorderSide(color: AppTheme.info),
                      minimumSize: const Size(double.infinity, 46),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          color: AppTheme.textSecond,
          fontSize: 12,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _infoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: child,
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppTheme.textSecond, size: 16),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: AppTheme.textSecond, fontSize: 11)),
              const SizedBox(height: 2),
              Text(value,
                  style: const TextStyle(
                      color: AppTheme.textPrimary, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _divider() => const Divider(
        color: Color(0xFF2C3E50),
        height: 1,
        thickness: 1,
      );
}
