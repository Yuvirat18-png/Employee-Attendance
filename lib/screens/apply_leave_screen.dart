import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_page_header.dart';

class ApplyLeaveScreen extends StatefulWidget {
  const ApplyLeaveScreen({super.key});

  @override
  State<ApplyLeaveScreen> createState() => _ApplyLeaveScreenState();
}

class _ApplyLeaveScreenState extends State<ApplyLeaveScreen> {
  DateTime? _leaveDate;
  final _reasonController = TextEditingController();
  bool _submitting = false;
  String? _message;
  bool _isError = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_leaveDate == null) {
      setState(() {
        _message = 'Please select a date.';
        _isError = true;
      });
      return;
    }
    final email = context.read<AuthProvider>().userEmail?.toLowerCase();
    if (email == null) return;

    setState(() {
      _submitting = true;
      _message = null;
    });

    try {
      final dateStr =
          '${_leaveDate!.year}-${_leaveDate!.month.toString().padLeft(2, '0')}-${_leaveDate!.day.toString().padLeft(2, '0')}';
      await ApiService.insertLeaveRequest(
        employeeEmail: email,
        leaveDate: dateStr,
        reason: _reasonController.text.trim().isEmpty
            ? null
            : _reasonController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _message = 'Leave application submitted. Pending admin approval.';
          _isError = false;
          _submitting = false;
          _leaveDate = null;
          _reasonController.clear();
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _message = e.toString();
          _isError = true;
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppPageHeader(title: 'Apply for Leave'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(
              _leaveDate == null
                  ? 'Select leave date'
                  : '${_leaveDate!.year}-${_leaveDate!.month.toString().padLeft(2, '0')}-${_leaveDate!.day.toString().padLeft(2, '0')}',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now(),
                lastDate: DateTime.now().add(const Duration(days: 365)),
              );
              if (date != null) setState(() => _leaveDate = date);
            },
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _reasonController,
            decoration: const InputDecoration(
              labelText: 'Reason (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          if (_message != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _message!,
                style: TextStyle(color: _isError ? Colors.red : Colors.green),
              ),
            ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: Text(_submitting ? 'Submitting…' : 'Submit leave request'),
          ),
        ],
      ),
    );
  }
}
