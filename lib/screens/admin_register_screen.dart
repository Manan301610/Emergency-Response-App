
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/admin_model.dart';
import '../providers/admin_provider.dart';
import '../utils/app_theme.dart';

class AdminRegisterScreen extends StatefulWidget {
  const AdminRegisterScreen({super.key});

  @override
  State<AdminRegisterScreen> createState() => _AdminRegisterScreenState();
}

class _AdminRegisterScreenState extends State<AdminRegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _fullNameController  = TextEditingController();
  final _usernameController  = TextEditingController();
  final _emailController     = TextEditingController();
  final _phoneController     = TextEditingController();
  final _passwordController  = TextEditingController();
  final _confirmPassController = TextEditingController();

  String _selectedDepartment = adminDepartments[0];
  bool _isPasswordVisible = false;
  bool _isConfirmVisible  = false;
  bool _isSubmitting      = false;

  @override
  void dispose() {
    _fullNameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPassController.dispose();
    super.dispose();
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    final provider = context.read<AdminProvider>();

    final error = await provider.registerAdminRequest(
      username:   _usernameController.text.trim(),
      password:   _passwordController.text.trim(),
      fullName:   _fullNameController.text.trim(),
      email:      _emailController.text.trim(),
      department: _selectedDepartment,
      phone:      _phoneController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppTheme.critical,
        ),
      );
    } else {
      _showSuccessDialog();
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.hourglass_top_rounded,
                color: AppTheme.warning, size: 56),
            SizedBox(height: 12),
            Text(
              'Request Submitted!',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.warning.withOpacity(0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.warning.withOpacity(0.3)),
              ),
              child: const Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_rounded,
                          color: AppTheme.warning, size: 16),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Your request is now pending',
                          style: TextStyle(
                            color: AppTheme.warning,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Text(
                    'The Default Admin will review your registration request. Once approved, you can login with your credentials.',
                    style: TextStyle(
                      color: AppTheme.textSecond,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Please contact the administrator if your request is not approved within 24 hours.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppTheme.textSecond, fontSize: 11),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back to Login'),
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
        title: const Text('Register as Admin'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.info.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: AppTheme.info.withOpacity(0.4), width: 2),
                  ),
                  child: const Icon(Icons.person_add_rounded,
                      color: AppTheme.info, size: 42),
                ),
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Admin Registration Request',
                  style: TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              const Center(
                child: Text(
                  'Fill in your details. The default admin will review and approve your request.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppTheme.textSecond, fontSize: 12),
                ),
              ),

              const SizedBox(height: 28),

              _sectionHeader('Personal Information'),
              const SizedBox(height: 12),

              _buildLabel('Full Name *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _fullNameController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. John Smith',
                  prefixIcon: Icon(Icons.badge_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Full name is required';
                  if (v.trim().length < 3) return 'Name must be at least 3 characters';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Email Address *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. john@charusat.edu.in',
                  prefixIcon: Icon(Icons.email_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email is required';
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if (!emailRegex.hasMatch(v.trim())) return 'Enter a valid email';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Phone Number *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'e.g. 9876543210',
                  prefixIcon: Icon(Icons.phone_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Phone number is required';
                  if (v.trim().length < 10) return 'Enter a valid phone number';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Department *'),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF2C3E50)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedDepartment,
                    dropdownColor: AppTheme.cardBg,
                    isExpanded: true,
                    style: const TextStyle(
                        color: AppTheme.textPrimary, fontSize: 15),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded,
                        color: AppTheme.textSecond),
                    items: adminDepartments
                        .map((d) => DropdownMenuItem(
                              value: d,
                              child: Text(d),
                            ))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _selectedDepartment = val!),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              _sectionHeader('Login Credentials'),
              const SizedBox(height: 12),

              _buildLabel('Username *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _usernameController,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Choose a unique username',
                  prefixIcon: Icon(Icons.alternate_email_rounded),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Username is required';
                  if (v.trim().length < 4) return 'Username must be at least 4 characters';
                  if (v.contains(' ')) return 'Username cannot contain spaces';
                  if (v.trim().toLowerCase() == 'admin') return '"admin" is reserved. Choose another username';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Password *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _passwordController,
                obscureText: !_isPasswordVisible,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Min 8 chars, include number & symbol',
                  prefixIcon: const Icon(Icons.lock_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: AppTheme.textSecond,
                    ),
                    onPressed: () =>
                        setState(() => _isPasswordVisible = !_isPasswordVisible),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Password is required';
                  if (v.trim().length < 8) return 'Password must be at least 8 characters';
                  return null;
                },
              ),

              const SizedBox(height: 14),

              _buildLabel('Confirm Password *'),
              const SizedBox(height: 8),
              TextFormField(
                controller: _confirmPassController,
                obscureText: !_isConfirmVisible,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Re-enter your password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isConfirmVisible
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: AppTheme.textSecond,
                    ),
                    onPressed: () =>
                        setState(() => _isConfirmVisible = !_isConfirmVisible),
                  ),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Please confirm your password';
                  if (v.trim() != _passwordController.text.trim()) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 32),

              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.info,
                  minimumSize: const Size(double.infinity, 54),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2.5),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.send_rounded, size: 20),
                          SizedBox(width: 10),
                          Text(
                            'SUBMIT REGISTRATION REQUEST',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
              ),

              const SizedBox(height: 20),

              Center(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Already approved? Back to Login',
                    style: TextStyle(color: AppTheme.textSecond, fontSize: 12),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) {
    return Row(
      children: [
        Container(
            width: 3, height: 16,
            color: AppTheme.accent,
            margin: const EdgeInsets.only(right: 8)),
        Text(title,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            )),
        const SizedBox(width: 10),
        Expanded(child: Divider(color: AppTheme.accent.withOpacity(0.2))),
      ],
    );
  }

  Widget _buildLabel(String label) {
    return Text(label,
        style: const TextStyle(
            color: AppTheme.textSecond,
            fontSize: 12,
            fontWeight: FontWeight.w500));
  }
}
