
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/incident_model.dart';

class IncidentProvider extends ChangeNotifier {
  late Box<Incident> _incidentBox;
  List<Incident> _incidents = [];

  String _searchQuery    = '';
  String _filterStatus   = 'All';
  String _filterPriority = 'All';
  String _filterCategory = 'All';

  final _uuid = const Uuid();

  List<Incident> get incidents        => _incidents;
  String get searchQuery              => _searchQuery;
  String get filterStatus             => _filterStatus;
  String get filterPriority           => _filterPriority;
  String get filterCategory           => _filterCategory;

  int get totalIncidents    => _incidents.length;
  int get activeIncidents   => _incidents.where((i) => i.status != 'Resolved').length;
  int get resolvedIncidents => _incidents.where((i) => i.status == 'Resolved').length;
  int get criticalIncidents => _incidents.where((i) => i.priority == 'Critical').length;
  int get unsyncedCount     => _incidents.where((i) => !i.isSynced).length;

  Map<String, int> get priorityDistribution {
    final map = <String, int>{};
    for (var level in priorityLevels) {
      map[level] = _incidents.where((i) => i.priority == level).length;
    }
    return map;
  }

  List<Incident> get filteredIncidents {
    List<Incident> result = List.from(_incidents);

    if (_searchQuery.isNotEmpty) {
      result = result.where((i) =>
        i.id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        i.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        i.description.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }

    if (_filterStatus != 'All')   result = result.where((i) => i.status == _filterStatus).toList();
    if (_filterPriority != 'All') result = result.where((i) => i.priority == _filterPriority).toList();
    if (_filterCategory != 'All') result = result.where((i) => i.category == _filterCategory).toList();

    result.sort((a, b) {
      int p = b.priorityOrder.compareTo(a.priorityOrder);
      if (p != 0) return p;
      return b.reportedAt.compareTo(a.reportedAt);
    });

    return result;
  }

  Future<void> init() async {
    _incidentBox = Hive.box<Incident>('incidents');
    _loadIncidents();
  }

  void _loadIncidents() {
    _incidents = _incidentBox.values.toList();
    notifyListeners();
  }

  Future<String> addIncident({
    required String title,
    required String description,
    required String category,
    required String priority,
    required String location,
  }) async {
    final id = 'INC-${_uuid.v4().substring(0, 8).toUpperCase()}';
    final incident = Incident(
      id: id,
      title: title,
      description: description,
      category: category,
      priority: priority,
      location: location,
      reportedAt: DateTime.now(),
      isSynced: false,
    );
    await _incidentBox.put(id, incident);
    _loadIncidents();
    return id;
  }

  Future<void> updateStatus(String id, String newStatus) async {
    final incident = _incidentBox.get(id);
    if (incident != null) {
      incident.status = newStatus;
      await incident.save();
      _loadIncidents();
    }
  }

  Future<void> assignResponder(String id, String responder) async {
    final incident = _incidentBox.get(id);
    if (incident != null) {
      incident.assignedResponder = responder;
      await incident.save();
      _loadIncidents();
    }
  }

  Future<void> updatePriority(String id, String newPriority) async {
    final incident = _incidentBox.get(id);
    if (incident != null) {
      incident.priority = newPriority;
      await incident.save();
      _loadIncidents();
    }
  }

  Future<void> deleteIncident(String id) async {
    await _incidentBox.delete(id);
    _loadIncidents();
  }

  Incident? getIncidentById(String id) => _incidentBox.get(id);

  void setSearchQuery(String q)    { _searchQuery = q;    notifyListeners(); }
  void setFilterStatus(String s)   { _filterStatus = s;   notifyListeners(); }
  void setFilterPriority(String p) { _filterPriority = p; notifyListeners(); }
  void setFilterCategory(String c) { _filterCategory = c; notifyListeners(); }

  void resetFilters() {
    _searchQuery = ''; _filterStatus = 'All';
    _filterPriority = 'All'; _filterCategory = 'All';
    notifyListeners();
  }

  Future<void> syncOfflineIncidents() async {
    final unsynced = _incidentBox.values.where((i) => !i.isSynced).toList();
    for (var incident in unsynced) {
      incident.isSynced = true;
      await incident.save();
    }
    _loadIncidents();
  }

  Future<void> seedSampleData() async {
    if (_incidents.isNotEmpty) return;

    final samples = [
      { 'title': 'Building Fire on 3rd Floor',        'description': 'Fire detected in server room on 3rd floor of Block A.', 'category': 'Fire',           'priority': 'Critical', 'location': 'Block A, 3rd Floor'        },
      { 'title': 'Medical Emergency - Cardiac Arrest', 'description': 'Employee collapsed near cafeteria, needs immediate help.', 'category': 'Medical',       'priority': 'Critical', 'location': 'Cafeteria, Ground Floor'   },
      { 'title': 'Unauthorized Access at Gate 2',      'description': 'Unknown person trying to enter without ID badge.',        'category': 'Security',      'priority': 'High',     'location': 'Main Gate 2'               },
      { 'title': 'Water Pipe Burst',                   'description': 'Water pipe burst in basement causing flooding.',          'category': 'Infrastructure','priority': 'Medium',   'location': 'Basement Level B1'         },
      { 'title': 'Minor Slip and Fall',                'description': 'Employee slipped on wet floor near washroom.',            'category': 'Accident',      'priority': 'Low',      'location': 'Washroom Corridor, Block B' },
    ];

    for (var data in samples) {
      await addIncident(
        title: data['title']!, description: data['description']!,
        category: data['category']!, priority: data['priority']!, location: data['location']!,
      );
    }

    if (_incidents.length >= 5) {
      await updateStatus(_incidents[2].id, 'In Progress');
      await updateStatus(_incidents[4].id, 'Resolved');
    }
  }
}
