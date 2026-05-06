
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/incident_model.dart';
import '../providers/incident_provider.dart';
import '../utils/app_theme.dart';
import '../widgets/incident_card.dart';
import 'incident_detail_screen.dart';

class SearchFilterScreen extends StatefulWidget {
  const SearchFilterScreen({super.key});

  @override
  State<SearchFilterScreen> createState() => _SearchFilterScreenState();
}

class _SearchFilterScreenState extends State<SearchFilterScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('Search & Filter'),
        actions: [
          Consumer<IncidentProvider>(
            builder: (_, provider, __) => TextButton(
              onPressed: () {
                provider.resetFilters();
                _searchController.clear();
              },
              child: const Text(
                'Reset',
                style: TextStyle(color: AppTheme.accent),
              ),
            ),
          ),
        ],
      ),

      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Consumer<IncidentProvider>(
              builder: (_, provider, __) => TextField(
                controller: _searchController,
                style: const TextStyle(color: AppTheme.textPrimary),
                onChanged: provider.setSearchQuery,
                decoration: InputDecoration(
                  hintText: 'Search by ID or keyword...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded,
                              color: AppTheme.textSecond),
                          onPressed: () {
                            _searchController.clear();
                            provider.setSearchQuery('');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: AppTheme.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppTheme.accent),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Consumer<IncidentProvider>(
              builder: (_, provider, __) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FilterRow(
                    label: 'Status',
                    options: ['All', ...statusTypes],
                    selected: provider.filterStatus,
                    onSelected: provider.setFilterStatus,
                    colorBuilder: (opt) => opt == 'All'
                        ? AppTheme.textSecond
                        : AppTheme.statusColor(opt),
                  ),

                  const SizedBox(height: 10),

                  _FilterRow(
                    label: 'Priority',
                    options: ['All', ...priorityLevels],
                    selected: provider.filterPriority,
                    onSelected: provider.setFilterPriority,
                    colorBuilder: (opt) => opt == 'All'
                        ? AppTheme.textSecond
                        : AppTheme.priorityColor(opt),
                  ),

                  const SizedBox(height: 10),

                  _CategoryFilterRow(
                    selected: provider.filterCategory,
                    onSelected: provider.setFilterCategory,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 12),

          Consumer<IncidentProvider>(
            builder: (_, provider, __) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Text(
                    '${provider.filteredIncidents.length} results found',
                    style: const TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 12,
                    ),
                  ),
                  const Spacer(),
                  const Row(
                    children: [
                      Icon(Icons.sort_rounded,
                          color: AppTheme.textSecond, size: 14),
                      SizedBox(width: 4),
                      Text(
                        'Priority → Time',
                        style: TextStyle(
                            color: AppTheme.textSecond, fontSize: 11),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          Expanded(
            child: Consumer<IncidentProvider>(
              builder: (context, provider, _) {
                final results = provider.filteredIncidents;

                if (results.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          color: AppTheme.textSecond.withOpacity(0.3),
                          size: 70,
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No matching incidents',
                          style: TextStyle(color: AppTheme.textSecond),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Try adjusting your search or filters',
                          style: TextStyle(
                              color: AppTheme.textSecond, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 100),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final incident = results[index];
                    return IncidentCard(
                      incident: incident,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              IncidentDetailScreen(incidentId: incident.id),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterRow extends StatelessWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final Color Function(String) colorBuilder;

  const _FilterRow({
    required this.label,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.colorBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: 58,
          child: Text(
            label,
            style: const TextStyle(
              color: AppTheme.textSecond,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map((opt) {
                final isSelected = selected == opt;
                final color = colorBuilder(opt);

                return GestureDetector(
                  onTap: () => onSelected(opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? color.withOpacity(0.15)
                          : AppTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? color : const Color(0xFF2C3E50),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Text(
                      opt,
                      style: TextStyle(
                        color: isSelected ? color : AppTheme.textSecond,
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryFilterRow extends StatelessWidget {
  final String selected;
  final ValueChanged<String> onSelected;

  const _CategoryFilterRow({
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final options = ['All', ...incidentCategories];

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const SizedBox(
          width: 58,
          child: Text(
            'Category',
            style: TextStyle(
              color: AppTheme.textSecond,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options.map((opt) {
                final isSelected = selected == opt;

                return GestureDetector(
                  onTap: () => onSelected(opt),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.only(right: 8),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.info.withOpacity(0.15)
                          : AppTheme.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.info
                            : const Color(0xFF2C3E50),
                        width: isSelected ? 1.5 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        if (opt != 'All') ...[
                          Icon(
                            AppTheme.categoryIcon(opt),
                            size: 12,
                            color: isSelected
                                ? AppTheme.info
                                : AppTheme.textSecond,
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          opt,
                          style: TextStyle(
                            color: isSelected
                                ? AppTheme.info
                                : AppTheme.textSecond,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }
}
