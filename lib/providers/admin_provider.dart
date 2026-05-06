
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/admin_model.dart';

class AdminProvider extends ChangeNotifier {
  late Box<AdminUser> _adminBox;
  final _uuid = const Uuid();

  AdminUser? _currentAdmin;
  AdminUser? get currentAdmin => _currentAdmin;
  bool get isLoggedIn => _currentAdmin != null;
  bool get isDefaultAdmin => _currentAdmin?.isDefault == true;

  List<AdminUser> get allAdmins => _adminBox.values.toList();

  List<AdminUser> get pendingRequests =>
      _adminBox.values.where((a) => a.status == 'pending').toList();

  List<AdminUser> get approvedAdmins =>
      _adminBox.values.where((a) => a.status == 'approved').toList();

  int get pendingCount => pendingRequests.length;

  Future<void> init() async {
    _adminBox = Hive.box<AdminUser>('admins');
    await _seedDefaultAdmin();

    _adminBox.watch().listen((_) {
      notifyListeners();
    });

    notifyListeners();
  }

  Future<void> _seedDefaultAdmin() async {
    final existingDefault = _adminBox.values
        .where((a) => a.isDefault)
        .toList();

    if (existingDefault.isEmpty) {
      final defaultAdmin = AdminUser(
        id:          'DEFAULT_ADMIN',
        username:    'admin',
        password:    'Admin@charusat',
        fullName:    'System Administrator',
        email:       'admin@charusat.edu.in',
        department:  'Administration',
        phone:       '0000000000',
        status:      'approved',
        isDefault:   true,
        requestedAt: DateTime.now(),
      );
      await _adminBox.put('DEFAULT_ADMIN', defaultAdmin);
    }
  }

  Future<String?> login(String username, String password) async {
    final matches = _adminBox.values
        .where((a) => a.username.toLowerCase() == username.toLowerCase())
        .toList();

    if (matches.isEmpty) {
      return 'Username not found';
    }

    final admin = matches.first;

    if (admin.password != password) {
      return 'Incorrect password';
    }

    if (admin.status == 'pending') {
      return 'Your request is still pending approval by the default admin.';
    }

    if (admin.status == 'rejected') {
      return 'Your admin request was rejected. Contact the system administrator.';
    }

    _currentAdmin = admin;
    notifyListeners();
    return null;
  }

  void logout() {
    _currentAdmin = null;
    notifyListeners();
  }

  Future<String?> registerAdminRequest({
    required String username,
    required String password,
    required String fullName,
    required String email,
    required String department,
    required String phone,
  }) async {
    final existing = _adminBox.values
        .where((a) => a.username.toLowerCase() == username.toLowerCase())
        .toList();

    if (existing.isNotEmpty) {
      return 'Username "$username" is already taken. Choose another.';
    }

    final existingEmail = _adminBox.values
        .where((a) => a.email.toLowerCase() == email.toLowerCase())
        .toList();

    if (existingEmail.isNotEmpty) {
      return 'This email is already registered.';
    }

    final id = _uuid.v4();
    final newAdmin = AdminUser(
      id:          id,
      username:    username,
      password:    password,
      fullName:    fullName,
      email:       email,
      department:  department,
      phone:       phone,
      status:      'pending',
      isDefault:   false,
      requestedAt: DateTime.now(),
    );

    await _adminBox.put(id, newAdmin);
    notifyListeners();
    return null;
  }

  Future<void> approveRequest(String adminId) async {
    final admin = _adminBox.get(adminId);
    if (admin != null) {
      admin.status = 'approved';
      await admin.save();
      notifyListeners();
    }
  }

  Future<void> rejectRequest(String adminId) async {
    final admin = _adminBox.get(adminId);
    if (admin != null) {
      admin.status = 'rejected';
      await admin.save();
      notifyListeners();
    }
  }

  Future<void> deleteAdmin(String adminId) async {
    await _adminBox.delete(adminId);
    notifyListeners();
  }
}
