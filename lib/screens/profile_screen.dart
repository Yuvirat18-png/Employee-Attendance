import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_page_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final email = context.read<AuthProvider>().userEmail?.toLowerCase();
    if (email == null) {
      setState(() => _loading = false);
      return;
    }
    final data = await ApiService.getEmployeeByEmail(email);
    if (mounted) {
      setState(() {
        _profile = data;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final profile = _profile;
    final fields = [
      ('Employee Name', profile?['name'] ?? auth.userName ?? '—'),
      ('Employee ID', profile?['id']?.toString().substring(0, 8) ?? auth.user?.toString() ?? '—'),
      ('Department', profile?['department'] ?? '—'),
      ('Designation', profile?['designation'] ?? '—'),
      ('Email', profile?['email'] ?? auth.userEmail ?? '—'),
      ('Phone Number', profile?['phone'] ?? '—'),
      (
        'Date of Joining',
        profile?['date_of_joining'] != null
            ? DateTime.tryParse(profile!['date_of_joining'].toString())
                ?.toIso8601String()
                .substring(0, 10) ??
                '—'
            : '—'
      ),
    ];

    return Scaffold(
      appBar: const AppPageHeader(title: 'Profile'),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (profile?['photo_url'] != null)
                  Center(
                    child: Image.network(
                      profile!['photo_url'].toString(),
                      height: 120,
                      width: 120,
                      fit: BoxFit.cover,
                    ),
                  ),
                const SizedBox(height: 16),
                ...fields.map(
                  (e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 140,
                          child: Text(
                            e.$1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Expanded(child: Text(e.$2.toString())),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
