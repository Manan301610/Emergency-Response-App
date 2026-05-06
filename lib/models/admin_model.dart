
import 'package:hive/hive.dart';

part 'admin_model.g.dart';

@HiveType(typeId: 1)
class AdminUser extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String username;

  @HiveField(2)
  String password;

  @HiveField(3)
  String fullName;

  @HiveField(4)
  String email;

  @HiveField(5)
  String department;

  @HiveField(6)
  String phone;

  @HiveField(7)
  String status;

  @HiveField(8)
  bool isDefault;

  @HiveField(9)
  DateTime requestedAt;

  AdminUser({
    required this.id,
    required this.username,
    required this.password,
    required this.fullName,
    required this.email,
    required this.department,
    required this.phone,
    this.status = 'pending',
    this.isDefault = false,
    required this.requestedAt,
  });
}

const List<String> adminDepartments = [
  'Security',
  'Medical',
  'Fire Safety',
  'Infrastructure',
  'IT',
  'Administration',
  'Other',
];
