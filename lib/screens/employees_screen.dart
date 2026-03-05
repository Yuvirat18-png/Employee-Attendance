import 'dart:ui';

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../services/auth_api_service.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/styled_page_header.dart';

class EmployeesScreen extends StatefulWidget {
  const EmployeesScreen({super.key});

  @override
  State<EmployeesScreen> createState() => _EmployeesScreenState();
}

class _EmployeesScreenState extends State<EmployeesScreen> {
  List<Map<String, dynamic>> _employees = [];
  bool _loading = true;
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _salaryController = TextEditingController();
  String _formError = '';
  bool _submitting = false;
  Map<String, dynamic>? _editingEmployee;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _salaryController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final list = await ApiService.getEmployees();
      if (mounted) {
        setState(() {
          _employees = list;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _employees = [];
          _loading = false;
        });
      }
    }
  }

  Future<bool> _addEmployee(
    BuildContext? dialogContext, {
    BuildContext? scaffoldContext,
    void Function(void Function())? setDialogState,
  }) async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final salaryStr = _salaryController.text.trim();
    final salary = double.tryParse(salaryStr) ?? 0;

    if (name.isEmpty) {
      setState(() => _formError = 'Name is required.');
      setDialogState?.call(() {});
      _showErrorSnackBar(scaffoldContext ?? dialogContext, 'Name is required.');
      return false;
    }
    if (email.isEmpty) {
      setState(() => _formError = 'Email is required.');
      setDialogState?.call(() {});
      _showErrorSnackBar(scaffoldContext ?? dialogContext, 'Email is required.');
      return false;
    }

    setState(() {
      _formError = '';
      _submitting = true;
    });
    setDialogState?.call(() {});

    try {
      await ApiService.createEmployee(
        name: name,
        email: email,
        salaryPerDay: salary,
      );
      try {
        await AuthApiService.register(
          name: name,
          email: email,
          password: _passwordController.text,
          confirmPassword: _passwordController.text,
          role: 'user',
        );
      } catch (_) {
        // Backend may not be running; employee is still in Supabase
      }
      if (mounted) {
        setState(() {
          _submitting = false;
          _nameController.clear();
          _emailController.clear();
          _passwordController.clear();
          _salaryController.clear();
        });
        setDialogState?.call(() {});
        _load();
        return true;
      }
      return false;
    } catch (e) {
      final message = e.toString().replaceFirst('Exception: ', '');
      final userMessage = e.toString().contains('23505')
          ? 'Email already registered.'
          : message;
      if (mounted) {
        setState(() {
          _formError = userMessage;
          _submitting = false;
        });
      }
      setDialogState?.call(() {});
      _showErrorSnackBar(scaffoldContext ?? dialogContext, userMessage);
      return false;
    }
  }

  Future<bool> _updateEmployee(
    BuildContext? dialogContext, {
    BuildContext? scaffoldContext,
    void Function(void Function())? setDialogState,
  }) async {
    final id = _editingEmployee?['id']?.toString();
    if (id == null || id.isEmpty) {
      setDialogState?.call(() {});
      _showErrorSnackBar(
          scaffoldContext ?? dialogContext,
          'Could not update: missing employee id. Try refreshing the list.');
      return false;
    }
    final name = _nameController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final salaryStr = _salaryController.text.trim();
    final salary = double.tryParse(salaryStr) ?? 0;

    if (name.isEmpty) {
      setDialogState?.call(() {});
      _showErrorSnackBar(scaffoldContext ?? dialogContext, 'Name is required.');
      return false;
    }
    if (email.isEmpty) {
      setDialogState?.call(() {});
      _showErrorSnackBar(scaffoldContext ?? dialogContext, 'Email is required.');
      return false;
    }

    setState(() => _submitting = true);
    setDialogState?.call(() {});

    try {
      await ApiService.updateEmployee(id, name: name, email: email, salaryPerDay: salary);
      if (mounted) {
        setState(() {
          _submitting = false;
          _editingEmployee = null;
          _nameController.clear();
          _emailController.clear();
          _salaryController.clear();
        });
        setDialogState?.call(() {});
        _showSuccessSnackBar(scaffoldContext ?? dialogContext, 'Employee updated.');
        _load();
        return true;
      }
      return false;
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception: ', '');
      final userMessage = msg.contains('23505')
          ? 'Email already registered.'
          : msg.contains('row-level security') || msg.contains('RLS')
              ? 'Permission denied. Allow UPDATE on employees in Supabase RLS.'
              : msg;
      if (mounted) {
        setState(() {
          _formError = userMessage;
          _submitting = false;
        });
      }
      setDialogState?.call(() {});
      _showErrorSnackBar(scaffoldContext ?? dialogContext, userMessage);
      return false;
    }
  }

  Future<void> _confirmDelete(BuildContext context, Map<String, dynamic> e) async {
    final name = e['name']?.toString() ?? 'Unknown';
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete employee'),
        content: Text('Delete $name? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final id = e['id']?.toString();
    if (id == null || id.isEmpty) {
      _showErrorSnackBar(context, 'Could not delete: missing employee id. Try refreshing the list.');
      return;
    }
    try {
      await ApiService.deleteEmployee(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Employee deleted.')),
        );
        _load();
      }
    } catch (err) {
      if (context.mounted) {
        final msg = err.toString().replaceFirst('Exception: ', '');
        final userMsg = msg.contains('row-level security') || msg.contains('RLS')
            ? 'Permission denied. Allow DELETE on employees in Supabase RLS.'
            : msg;
        _showErrorSnackBar(context, userMsg);
      }
    }
  }

  void _showSuccessSnackBar(BuildContext? context, String message) {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green.shade700,
        ),
      );
    }
  }

  void _showErrorSnackBar(BuildContext? context, String message) {
    if (context != null && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  static const Color _accentPurple = Color(0xFF7C4DFF);
  static const Color _cardBg = Color(0xFF16162A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const CosmicBackground(),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StyledPageHeader(title: 'Employees', backTo: '/home'),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(color: _accentPurple),
                        )
                      : _employees.isEmpty
                          ? Center(
                              child: Text(
                                'No employees yet. Tap + to add.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 16,
                                ),
                              ),
                            )
                          : _buildEmployeeList(context),
                ),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            right: 16,
            child: _buildFAB(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEmployeeList(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              decoration: BoxDecoration(
                color: _cardBg.withOpacity(0.85),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _accentPurple.withOpacity(0.4),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: _accentPurple.withOpacity(0.12),
                    blurRadius: 20,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24,
                  headingTextStyle: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                  dataTextStyle: const TextStyle(color: Colors.white, fontSize: 14),
                  columns: const [
                    DataColumn(label: Text('Name')),
                    DataColumn(label: Text('Email')),
                    DataColumn(label: Text('Salary/day')),
                    DataColumn(label: Text('Actions')),
                  ],
                  rows: _employees.map((e) {
                    return DataRow(
                      cells: [
                        DataCell(Text(e['name']?.toString() ?? '')),
                        DataCell(Text(e['email']?.toString() ?? '')),
                        DataCell(Text(
                            '\$${((e['salary_per_day'] ?? 0) as num).toStringAsFixed(2)}')),
                        DataCell(
                          ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 260),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _ActionBtn(
                                  icon: Icons.edit,
                                  label: 'Edit',
                                  onPressed: () => _showEditDialog(context, e),
                                  accentColor: _accentPurple,
                                ),
                                _ActionBtn(
                                  icon: Icons.delete,
                                  label: 'Delete',
                                  onPressed: () => _confirmDelete(context, e),
                                  accentColor: _accentPurple,
                                ),
                                _ActionBtn(
                                  icon: Icons.save,
                                  label: 'Save',
                                  onPressed: () => _showEditDialog(context, e),
                                  accentColor: _accentPurple,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFAB(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showAddDialog(context),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _accentPurple,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: _accentPurple.withOpacity(0.5),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(Icons.add, color: Colors.white, size: 26),
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    setState(() {
      _formError = '';
      _editingEmployee = null;
      _nameController.clear();
      _emailController.clear();
      _passwordController.clear();
      _salaryController.clear();
    });
    _showEmployeeDialog(context);
  }

  void _showEditDialog(BuildContext context, Map<String, dynamic> e) {
    setState(() {
      _formError = '';
      _editingEmployee = e;
      _nameController.text = e['name']?.toString() ?? '';
      _emailController.text = e['email']?.toString() ?? '';
      _salaryController.text =
          ((e['salary_per_day'] ?? 0) as num).toString();
      _passwordController.clear();
    });
    _showEmployeeDialog(context);
  }

  void _showEmployeeDialog(BuildContext context) {
    final screenContext = context;
    final isEditing = _editingEmployee != null;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(isEditing ? 'Edit employee' : 'Add employee'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_formError.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _formError,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full name',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  if (!isEditing) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password (for login)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    controller: _salaryController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Salary per day',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: _submitting ? null : () => Navigator.of(ctx).pop(),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: _submitting
                    ? null
                    : () async {
                        final ok = isEditing
                            ? await _updateEmployee(ctx,
                                scaffoldContext: screenContext,
                                setDialogState: setDialogState)
                            : await _addEmployee(ctx,
                                scaffoldContext: screenContext,
                                setDialogState: setDialogState);
                        if (ctx.mounted && ok) Navigator.of(ctx).pop();
                      },
                child: Text(
                  _submitting
                      ? (isEditing ? 'Saving…' : 'Adding…')
                      : (isEditing ? 'Save' : 'Add'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Larger tap target so Edit/Delete/Save register reliably (e.g. on web).
class _ActionBtn extends StatelessWidget {
  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.accentColor = const Color(0xFF7C4DFF),
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: accentColor),
                const SizedBox(width: 4),
                Text(label, style: TextStyle(color: accentColor, fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
