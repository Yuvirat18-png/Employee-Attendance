import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_page_header.dart';

class MarkAttendanceScreen extends StatefulWidget {
  const MarkAttendanceScreen({super.key});

  @override
  State<MarkAttendanceScreen> createState() => _MarkAttendanceScreenState();
}

class _MarkAttendanceScreenState extends State<MarkAttendanceScreen> {
  String _punchType = 'morning';
  double? _lat;
  double? _lng;
  double? _accuracy;
  String _locationError = '';
  bool _locationLoading = true;
  String _address = '';
  final _commentController = TextEditingController();
  Uint8List? _selfieBytes;
  String? _selfieExtension;
  bool _submitting = false;
  String? _message;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _getLocation() async {
    setState(() {
      _locationLoading = true;
      _locationError = '';
    });
    try {
      final pos = await Geolocator.getCurrentPosition();
      if (mounted) {
        setState(() {
          _lat = pos.latitude;
          _lng = pos.longitude;
          _accuracy = pos.accuracy;
          _locationLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _locationError = e.toString();
          _locationLoading = false;
        });
      }
    }
  }

  Future<void> _pickSelfie() async {
    final picker = ImagePicker();
    final xFile = await picker.pickImage(source: ImageSource.camera);
    if (xFile != null && mounted) {
      final bytes = await xFile.readAsBytes();
      if (mounted) {
        setState(() {
          _selfieBytes = bytes;
          _selfieExtension = xFile.name.split('.').last;
        });
      }
    }
  }

  Future<void> _submit() async {
    if (_lat == null && _lng == null) {
      setState(() {
        _message = 'Location is required.';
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

    final punchDate = DateTime.now().toIso8601String().substring(0, 10);
    try {
      final existing = await ApiService.getExistingPunch(
          email, punchDate, _punchType);
      if (existing != null) {
        setState(() {
          _message =
              'You have already marked $_punchType attendance for today.';
          _isError = true;
          _submitting = false;
        });
        return;
      }

      String? selfieUrl;
      if (_selfieBytes != null) {
        final ext = _selfieExtension ?? 'jpg';
        final fileName =
            '$email-$punchDate-$_punchType-${DateTime.now().millisecondsSinceEpoch}.$ext';
        selfieUrl =
            await ApiService.uploadSelfieBytes(fileName, _selfieBytes!);
      }

      final now = DateTime.now();
      final punchTime =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';
      await ApiService.insertAttendance({
        'employee_email': email,
        'punch_date': punchDate,
        'punch_time': punchTime,
        'punch_type': _punchType,
        'latitude': _lat,
        'longitude': _lng,
        'accuracy': _accuracy,
        'address': _address.isEmpty ? null : _address,
        'selfie_url': selfieUrl,
        'comment': _commentController.text.trim().isEmpty
            ? null
            : _commentController.text.trim(),
        'status': 'present',
      });

      if (mounted) {
        setState(() {
          _message =
              '${_punchType == 'morning' ? 'Morning' : 'Evening'} attendance marked successfully.';
          _isError = false;
          _submitting = false;
          _selfieBytes = null;
          _selfieExtension = null;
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
      appBar: const AppPageHeader(title: 'Mark Attendance'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Punch type'),
          Row(
            children: [
              Radio<String>(
                value: 'morning',
                groupValue: _punchType,
                onChanged: (v) => setState(() => _punchType = v!),
              ),
              const Text('Morning'),
              Radio<String>(
                value: 'evening',
                groupValue: _punchType,
                onChanged: (v) => setState(() => _punchType = v!),
              ),
              const Text('Evening'),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Location'),
          if (_locationLoading) const LinearProgressIndicator(),
          if (_locationError.isNotEmpty)
            Text(_locationError, style: const TextStyle(color: Colors.red)),
          if (_lat != null) ...[
            Text('Coordinates: $_lat, $_lng'),
            Text('Accuracy: ±${_accuracy?.toStringAsFixed(0)} m'),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Address (optional)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _address = v),
            ),
          ],
          const SizedBox(height: 16),
          OutlinedButton.icon(
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take selfie'),
            onPressed: _pickSelfie,
          ),
          if (_selfieBytes != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Image.memory(_selfieBytes!, height: 120, fit: BoxFit.cover),
            ),
          const SizedBox(height: 16),
          TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              labelText: 'Comment (optional)',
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
            child: Text(
                _submitting
                    ? 'Submitting…'
                    : 'Mark ${_punchType == 'morning' ? 'Morning' : 'Evening'} Attendance',
            ),
          ),
        ],
      ),
    );
  }
}
