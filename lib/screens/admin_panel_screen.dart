

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/admin_model.dart';
import '../models/incident_model.dart';
import '../providers/admin_provider.dart';
import '../providers/incident_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/priority_badge.dart';
import '../widgets/status_chip.dart';
import 'incident_detail_screen.dart';

class AdminPanelScreen extends StatefulWidget {
  final bool isDefaultAdmin;

  const AdminPanelScreen({super.key, required this.isDefaultAdmin});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: widget.isDefaultAdmin ? 4 : 3,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Logout?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('Are you sure you want to logout from admin?',
            style: TextStyle(color: AppTheme.textSecond)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecond)),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AdminProvider>().logout();
              Navigator.pop(context);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.critical),
            child: const Text('Logout'),
          ),
        ],
      ),
    );
  }

  void _showQuickActions(BuildContext context, Incident incident) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        final provider = context.read<IncidentProvider>();
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(AppTheme.categoryIcon(incident.category),
                      color: AppTheme.priorityColor(incident.priority), size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      incident.title,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PriorityBadge(priority: incident.priority),
                ],
              ),
              const SizedBox(height: 6),
              Text(incident.id,
                  style: const TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 11,
                      fontFamily: 'monospace')),

              const Divider(color: Color(0xFF2C3E50), height: 24),

              const Text('Update Status',
                  style: TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Row(
                children: statusTypes.map((status) {
                  final isActive = incident.status == status;
                  final color = AppTheme.statusColor(status);
                  return Expanded(
                    child: GestureDetector(
                      onTap: isActive
                          ? null
                          : () async {
                              await provider.updateStatus(incident.id, status);
                              if (context.mounted) Navigator.pop(context);
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isActive
                              ? color.withOpacity(0.2)
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isActive ? color : const Color(0xFF2C3E50),
                            width: isActive ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          status,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isActive ? color : AppTheme.textSecond,
                            fontSize: 11,
                            fontWeight: isActive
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

              const Text('Change Priority',
                  style: TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 10),
              Row(
                children: priorityLevels.map((level) {
                  final isActive = incident.priority == level;
                  final color = AppTheme.priorityColor(level);
                  return Expanded(
                    child: GestureDetector(
                      onTap: isActive
                          ? null
                          : () async {
                              await provider.updatePriority(incident.id, level);
                              if (context.mounted) Navigator.pop(context);
                            },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isActive
                              ? color.withOpacity(0.2)
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isActive ? color : const Color(0xFF2C3E50),
                            width: isActive ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          level,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isActive ? color : AppTheme.textSecond,
                            fontSize: 10,
                            fontWeight: isActive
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

              const Text('Assign Responder',
                  style: TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 12,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: responders.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final r = responders[i];
                    final isAssigned = incident.assignedResponder == r;
                    return GestureDetector(
                      onTap: () async {
                        await provider.assignResponder(incident.id, r);
                        if (context.mounted) Navigator.pop(context);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isAssigned
                              ? AppTheme.info.withOpacity(0.15)
                              : AppTheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isAssigned
                                ? AppTheme.info
                                : const Color(0xFF2C3E50),
                          ),
                        ),
                        child: Text(
                          r,
                          style: TextStyle(
                            color:
                                isAssigned ? AppTheme.info : AppTheme.textSecond,
                            fontSize: 11,
                            fontWeight: isAssigned
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) =>
                              IncidentDetailScreen(incidentId: incident.id),
                        ));
                      },
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Full Details'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.info,
                        side: const BorderSide(color: AppTheme.info),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.pop(context);
                        final confirm = await _confirmDelete(context);
                        if (confirm == true) {
                          if (context.mounted) {
                            context.read<IncidentProvider>()
                                .deleteIncident(incident.id);
                          }
                        }
                      },
                      icon: const Icon(Icons.delete_rounded, size: 16),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.critical,
                        side: const BorderSide(color: AppTheme.critical),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<bool?> _confirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        title: const Text('Delete Incident?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('This cannot be undone.',
            style: TextStyle(color: AppTheme.textSecond)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecond)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style:
                ElevatedButton.styleFrom(backgroundColor: AppTheme.critical),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.admin_panel_settings_rounded,
                color: AppTheme.accent, size: 20),
            SizedBox(width: 8),
            Text('Admin Control Panel'),
          ],
        ),
        actions: [
          Consumer<IncidentProvider>(
            builder: (_, provider, __) => provider.unsyncedCount > 0
                ? IconButton(
                    icon: Badge(
                      label: Text('${provider.unsyncedCount}'),
                      backgroundColor: AppTheme.warning,
                      child: const Icon(Icons.sync_rounded),
                    ),
                    onPressed: () async {
                      await provider.syncOfflineIncidents();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('All incidents synced!'),
                            backgroundColor: AppTheme.success,
                          ),
                        );
                      }
                    },
                  )
                : const SizedBox.shrink(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppTheme.accent,
          labelColor: AppTheme.accent,
          unselectedLabelColor: AppTheme.textSecond,
          tabs: [
            const Tab(text: 'All'),
            const Tab(text: 'Active'),
            const Tab(text: 'Resolved'),
            if (widget.isDefaultAdmin)
              Consumer<AdminProvider>(
                builder: (_, adminProvider, __) => Tab(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Requests'),
                      if (adminProvider.pendingCount > 0) ...
                        [
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.warning,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${adminProvider.pendingCount}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),

      body: Consumer<IncidentProvider>(
        builder: (context, provider, _) {
          return Column(
            children: [
              Consumer<AdminProvider>(
                builder: (_, adminProvider, __) {
                  final admin = adminProvider.currentAdmin;
                  if (admin == null) return const SizedBox.shrink();
                  return Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    color: AppTheme.primaryMid,
                    child: Row(
                      children: [
                        const Icon(Icons.person_rounded,
                            color: AppTheme.accent, size: 14),
                        const SizedBox(width: 6),
                        Text(
                          'Logged in as: ${admin.fullName}',
                          style: const TextStyle(
                              color: AppTheme.textSecond, fontSize: 11),
                        ),
                        if (admin.isDefault) ...
                          [
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                    color: AppTheme.accent.withOpacity(0.4)),
                              ),
                              child: const Text('DEFAULT ADMIN',
                                  style: TextStyle(
                                      color: AppTheme.accent,
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.5)),
                            ),
                          ],
                      ],
                    ),
                  );
                },
              ),

              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                color: AppTheme.surface,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _miniStat('Total', '${provider.totalIncidents}',
                        AppTheme.info),
                    _miniStat('Active', '${provider.activeIncidents}',
                        AppTheme.warning),
                    _miniStat('Resolved', '${provider.resolvedIncidents}',
                        AppTheme.success),
                    _miniStat('Critical', '${provider.criticalIncidents}',
                        AppTheme.critical),
                    _miniStat('Unsynced', '${provider.unsyncedCount}',
                        AppTheme.textSecond),
                  ],
                ),
              ),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _IncidentManagementList(
                      incidents: provider.filteredIncidents,
                      onTap: (i) => _showQuickActions(context, i),
                    ),
                    _IncidentManagementList(
                      incidents: provider.filteredIncidents
                          .where((i) => i.status != 'Resolved')
                          .toList(),
                      onTap: (i) => _showQuickActions(context, i),
                    ),
                    _IncidentManagementList(
                      incidents: provider.filteredIncidents
                          .where((i) => i.status == 'Resolved')
                          .toList(),
                      onTap: (i) => _showQuickActions(context, i),
                    ),
                    if (widget.isDefaultAdmin)
                      const _PendingRequestsList(),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color, fontSize: 18, fontWeight: FontWeight.w800)),
        Text(label,
            style:
                const TextStyle(color: AppTheme.textSecond, fontSize: 9)),
      ],
    );
  }
}

class _IncidentManagementList extends StatelessWidget {
  final List<Incident> incidents;
  final Function(Incident) onTap;

  const _IncidentManagementList({
    required this.incidents,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    if (incidents.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.check_circle_outline_rounded,
                color: AppTheme.success, size: 60),
            SizedBox(height: 12),
            Text('No incidents here',
                style: TextStyle(color: AppTheme.textSecond)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 30),
      itemCount: incidents.length,
      itemBuilder: (context, index) {
        final incident = incidents[index];
        final priorityColor = AppTheme.priorityColor(incident.priority);

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(
            color: AppTheme.cardBg,
            borderRadius: BorderRadius.circular(14),
            border: Border(
              left: BorderSide(color: priorityColor, width: 4),
            ),
          ),
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            onTap: () => onTap(incident),

            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: priorityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                AppTheme.categoryIcon(incident.category),
                color: priorityColor,
                size: 20,
              ),
            ),

            title: Text(
              incident.title,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(
                  '${incident.id}  •  ${DateFormat('MMM dd, hh:mm a').format(incident.reportedAt)}',
                  style: const TextStyle(
                    color: AppTheme.textSecond,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    StatusChip(status: incident.status),
                    const SizedBox(width: 6),
                    PriorityBadge(priority: incident.priority),
                    const Spacer(),
                    if (incident.assignedResponder != null)
                      Row(
                        children: [
                          const Icon(Icons.person_rounded,
                              color: AppTheme.info, size: 11),
                          const SizedBox(width: 3),
                          Text(
                            incident.assignedResponder!,
                            style: const TextStyle(
                                color: AppTheme.info, fontSize: 10),
                          ),
                        ],
                      )
                    else
                      const Text('Unassigned',
                          style: TextStyle(
                              color: AppTheme.textSecond, fontSize: 10)),
                  ],
                ),
              ],
            ),

            trailing: const Icon(
              Icons.tune_rounded,
              color: AppTheme.textSecond,
              size: 18,
            ),
          ),
        );
      },
    );
  }
}

class _PendingRequestsList extends StatelessWidget {
  const _PendingRequestsList();

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, adminProvider, _) {
        final pending  = adminProvider.pendingRequests;
        final approved = adminProvider.approvedAdmins
            .where((a) => !a.isDefault)
            .toList();

        if (pending.isEmpty && approved.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.group_rounded, color: AppTheme.textSecond, size: 60),
                SizedBox(height: 12),
                Text('No admin requests yet',
                    style: TextStyle(color: AppTheme.textSecond)),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (pending.isNotEmpty) ...[
              Row(children: [
                Container(width: 3, height: 14, color: AppTheme.warning,
                    margin: const EdgeInsets.only(right: 8)),
                Text('Pending Requests (${pending.length})',
                    style: const TextStyle(color: AppTheme.warning,
                        fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
              const SizedBox(height: 10),
              ...pending.map((admin) => _AdminRequestCard(
                    admin: admin,
                    onApprove: () async {
                      await adminProvider.approveRequest(admin.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${admin.fullName} approved!'),
                          backgroundColor: AppTheme.success,
                        ));
                      }
                    },
                    onReject: () async {
                      await adminProvider.rejectRequest(admin.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          content: Text('${admin.fullName} request rejected.'),
                          backgroundColor: AppTheme.critical,
                        ));
                      }
                    },
                  )),
              const SizedBox(height: 20),
            ],

            if (approved.isNotEmpty) ...[
              Row(children: [
                Container(width: 3, height: 14, color: AppTheme.success,
                    margin: const EdgeInsets.only(right: 8)),
                Text('Approved Admins (${approved.length})',
                    style: const TextStyle(color: AppTheme.success,
                        fontWeight: FontWeight.w700, fontSize: 14)),
              ]),
              const SizedBox(height: 10),
              ...approved.map((admin) => _AdminRequestCard(
                    admin: admin,
                    isApproved: true,
                    onApprove: () {},
                    onReject: () async => adminProvider.deleteAdmin(admin.id),
                  )),
            ],
          ],
        );
      },
    );
  }
}

class _AdminRequestCard extends StatelessWidget {
  final AdminUser admin;
  final bool isApproved;
  final VoidCallback onApprove;
  final Future<void> Function() onReject;

  const _AdminRequestCard({
    required this.admin,
    this.isApproved = false,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = isApproved ? AppTheme.success : AppTheme.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: statusColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.person_rounded,
                    color: statusColor, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(admin.fullName,
                        style: const TextStyle(
                            color: AppTheme.textPrimary,
                            fontWeight: FontWeight.w700, fontSize: 15)),
                    Text('@${admin.username}',
                        style: const TextStyle(
                            color: AppTheme.textSecond,
                            fontFamily: 'monospace', fontSize: 11)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: statusColor.withOpacity(0.4)),
                ),
                child: Text(isApproved ? 'APPROVED' : 'PENDING',
                    style: TextStyle(color: statusColor, fontSize: 9,
                        fontWeight: FontWeight.w800)),
              ),
            ],
          ),

          const SizedBox(height: 12),

          _row(Icons.email_rounded, admin.email),
          const SizedBox(height: 4),
          _row(Icons.phone_rounded, admin.phone),
          const SizedBox(height: 4),
          _row(Icons.business_rounded, admin.department),
          const SizedBox(height: 4),
          _row(Icons.access_time_rounded,
              'Requested: ${DateFormat('MMM dd, yyyy • hh:mm a').format(admin.requestedAt)}'),

          if (!isApproved) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check_rounded, size: 16),
                    label: const Text('APPROVE'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.success,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: const Text('REJECT'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.critical,
                      side: const BorderSide(color: AppTheme.critical),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                ),
              ],
            ),
          ],

          if (isApproved) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: onReject,
              icon: const Icon(Icons.person_remove_rounded, size: 14),
              label: const Text('Remove Admin Access'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.critical,
                side: const BorderSide(color: AppTheme.critical),
                minimumSize: const Size(double.infinity, 36),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _row(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textSecond, size: 12),
        const SizedBox(width: 6),
        Expanded(child: Text(text,
            style: const TextStyle(color: AppTheme.textSecond, fontSize: 11))),
      ],
    );
  }
}
