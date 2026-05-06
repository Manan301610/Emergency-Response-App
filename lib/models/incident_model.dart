
import 'package:hive/hive.dart';

part 'incident_model.g.dart';

@HiveType(typeId: 0)
class Incident extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String description;

  @HiveField(3)
  String category;

  @HiveField(4)
  String priority;

  @HiveField(5)
  String location;

  @HiveField(6)
  String status;

  @HiveField(7)
  DateTime reportedAt;

  @HiveField(8)
  String? assignedResponder;

  @HiveField(9)
  bool isSynced;

  Incident({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.location,
    this.status = 'Reported',
    required this.reportedAt,
    this.assignedResponder,
    this.isSynced = false,
  });

  int get priorityOrder {
    switch (priority) {
      case 'Critical': return 4;
      case 'High':     return 3;
      case 'Medium':   return 2;
      case 'Low':      return 1;
      default:         return 0;
    }
  }
}

const List<String> incidentCategories = [
  'Medical',
  'Fire',
  'Security',
  'Natural Disaster',
  'Accident',
  'Infrastructure',
  'Other',
];

const List<String> priorityLevels = [
  'Low',
  'Medium',
  'High',
  'Critical',
];

const List<String> statusTypes = [
  'Reported',
  'In Progress',
  'Resolved',
];

const List<String> responders = [
  'Unit Alpha',
  'Unit Beta',
  'Unit Gamma',
  'Medical Team A',
  'Medical Team B',
  'Fire Brigade',
  'Security Team',
];
