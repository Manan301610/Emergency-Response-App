

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/incident_model.dart';
import '../providers/incident_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/incident_card.dart';
import 'incident_detail_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.emergency_rounded, color: AppTheme.accent, size: 20),
            SizedBox(width: 8),
            Text('Emergency Dashboard'),
          ],
        ),
        actions: [
          Consumer<IncidentProvider>(
            builder: (_, provider, __) => IconButton(
              icon: const Icon(Icons.data_exploration_rounded),
              tooltip: 'Load Sample Data',
              onPressed: () async {
                await provider.seedSampleData();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sample incidents loaded!'),
                      backgroundColor: AppTheme.success,
                    ),
                  );
                }
              },
            ),
          ),
        ],
      ),

      body: Consumer<IncidentProvider>(
        builder: (context, provider, _) {
          return RefreshIndicator(
            color: AppTheme.accent,
            backgroundColor: AppTheme.cardBg,
            onRefresh: provider.syncOfflineIncidents,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Overview',
                    style: TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 12,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Incident Control Center',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Total',
                          value: '${provider.totalIncidents}',
                          icon: Icons.all_inbox_rounded,
                          color: AppTheme.info,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Active',
                          value: '${provider.activeIncidents}',
                          icon: Icons.timelapse_rounded,
                          color: AppTheme.warning,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Resolved',
                          value: '${provider.resolvedIncidents}',
                          icon: Icons.check_circle_rounded,
                          color: AppTheme.success,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Critical',
                          value: '${provider.criticalIncidents}',
                          icon: Icons.warning_rounded,
                          color: AppTheme.critical,
                          pulsate: provider.criticalIncidents > 0,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  _sectionHeader('Priority Distribution'),
                  const SizedBox(height: 12),
                  _PriorityDistribution(distribution: provider.priorityDistribution),

                  const SizedBox(height: 24),

                  _sectionHeader('Browse by Category'),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 90,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: incidentCategories.map((cat) {
                        final count = provider.incidents
                            .where((i) => i.category == cat)
                            .length;
                        return _CategoryChip(
                          category: cat,
                          count: count,
                          onTap: () {
                            provider.setFilterCategory(cat);
                          },
                        );
                      }).toList(),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (provider.criticalIncidents > 0) ...[
                    _sectionHeader('🚨 Critical Incidents', urgent: true),
                    const SizedBox(height: 8),
                    ...provider.incidents
                        .where((i) => i.priority == 'Critical')
                        .take(3)
                        .map(
                          (incident) => IncidentCard(
                            incident: incident,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => IncidentDetailScreen(
                                    incidentId: incident.id),
                              ),
                            ),
                          ),
                        ),
                    const SizedBox(height: 16),
                  ],

                  _sectionHeader('Recent Incidents'),
                  const SizedBox(height: 8),
                  if (provider.incidents.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(30),
                        child: Column(
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              color: AppTheme.textSecond.withOpacity(0.3),
                              size: 60,
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'No incidents yet',
                              style: TextStyle(color: AppTheme.textSecond),
                            ),
                            const SizedBox(height: 6),
                            TextButton.icon(
                              onPressed: () => provider.seedSampleData(),
                              icon: const Icon(Icons.add_rounded,
                                  color: AppTheme.accent),
                              label: const Text(
                                'Load Sample Data',
                                style: TextStyle(color: AppTheme.accent),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ...provider.incidents.take(5).map(
                          (incident) => IncidentCard(
                            incident: incident,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => IncidentDetailScreen(
                                    incidentId: incident.id),
                              ),
                            ),
                          ),
                        ),

                  const SizedBox(height: 100),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _sectionHeader(String title, {bool urgent = false}) {
    return Text(
      title,
      style: TextStyle(
        color: urgent ? AppTheme.critical : AppTheme.textPrimary,
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool pulsate;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.pulsate = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: pulsate
            ? [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 16,
                  spreadRadius: 2,
                )
              ]
            : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                    color: AppTheme.textSecond, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriorityDistribution extends StatelessWidget {
  final Map<String, int> distribution;

  const _PriorityDistribution({required this.distribution});

  @override
  Widget build(BuildContext context) {
    final total = distribution.values.fold(0, (sum, v) => sum + v);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: priorityLevels.reversed.map((level) {
          final count = distribution[level] ?? 0;
          final pct = total > 0 ? count / total : 0.0;
          final color = AppTheme.priorityColor(level);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              children: [
                SizedBox(
                  width: 68,
                  child: Text(
                    level,
                    style: TextStyle(
                        color: color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),

                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: pct,
                      backgroundColor: color.withOpacity(0.1),
                      color: color,
                      minHeight: 8,
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                Text(
                  '$count',
                  style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  final int count;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.category,
    required this.count,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 90,
        margin: const EdgeInsets.only(right: 10),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFF2C3E50)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              AppTheme.categoryIcon(category),
              color: AppTheme.textSecond,
              size: 24,
            ),
            const SizedBox(height: 6),
            Text(
              category,
              style: const TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '$count',
              style: const TextStyle(
                color: AppTheme.textSecond,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
