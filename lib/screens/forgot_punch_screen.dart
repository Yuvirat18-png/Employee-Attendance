import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_page_header.dart';

class ForgotPunchScreen extends StatefulWidget {
  const ForgotPunchScreen({super.key});

  @override
  State<ForgotPunchScreen> createState() => _ForgotPunchScreenState();
}

class _ForgotPunchScreenState extends State<ForgotPunchScreen> {
  DateTime? _punchDate;
  String _punchType = 'morning';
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
    if (_punchDate == null) {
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
          '${_punchDate!.year}-${_punchDate!.month.toString().padLeft(2, '0')}-${_punchDate!.day.toString().padLeft(2, '0')}';
      await ApiService.insertForgotPunchRequest(
        employeeEmail: email,
        punchDate: dateStr,
        punchType: _punchType,
        reason: _reasonController.text.trim().isEmpty
            ? null
            : _reasonController.text.trim(),
      );
      if (mounted) {
        setState(() {
          _message =
              'Forgot punch request submitted. Pending admin approval.';
          _isError = false;
          _submitting = false;
          _punchDate = null;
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
      appBar: const AppPageHeader(title: 'Request Forgot Punch'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(
              _punchDate == null
                  ? 'Select date you forgot to punch'
                  : '${_punchDate!.year}-${_punchDate!.month.toString().padLeft(2, '0')}-${_punchDate!.day.toString().padLeft(2, '0')}',
            ),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
                firstDate: DateTime.now().subtract(const Duration(days: 365)),
                lastDate: DateTime.now(),
              );
              if (date != null) setState(() => _punchDate = date);
            },
          ),
          const SizedBox(height: 16),
          const Text('Punch type missed'),
          RadioListTile<String>(
            title: const Text('Morning'),
            value: 'morning',
            groupValue: _punchType,
            onChanged: (v) => setState(() => _punchType = v!),
          ),
          RadioListTile<String>(
            title: const Text('Evening'),
            value: 'evening',
            groupValue: _punchType,
            onChanged: (v) => setState(() => _punchType = v!),
          ),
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
            child: Text(_submitting ? 'Submitting…' : 'Submit request'),
          ),
        ],
      ),
    );
  }
}
