import 'dart:ui';

import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/styled_page_header.dart';

class ApprovalsScreen extends StatefulWidget {
  const ApprovalsScreen({super.key});

  @override
  State<ApprovalsScreen> createState() => _ApprovalsScreenState();
}

class _ApprovalsScreenState extends State<ApprovalsScreen> {
  List<Map<String, dynamic>> _leaveRequests = [];
  List<Map<String, dynamic>> _forgotRequests = [];
  bool _loading = true;
  String? _actioningId;

  static const Color _accentPurple = Color(0xFF7C4DFF);
  static const Color _cardBg = Color(0xFF16162A);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final leave = await ApiService.getPendingLeaveRequests();
    final forgot = await ApiService.getPendingForgotPunchRequests();
    if (mounted) {
      setState(() {
        _leaveRequests = leave;
        _forgotRequests = forgot;
        _loading = false;
      });
    }
  }

  Future<void> _handleLeave(String id, bool approve) async {
    setState(() => _actioningId = id);
    await ApiService.updateLeaveRequestStatus(
        id, approve ? 'approved' : 'rejected');
    await _load();
    if (mounted) setState(() => _actioningId = null);
  }

  Future<void> _handleForgotPunch(Map<String, dynamic> req, bool approve) async {
    setState(() => _actioningId = req['id']?.toString());
    if (approve) {
      await ApiService.insertAttendance({
        'employee_email': req['employee_email'],
        'punch_date': req['punch_date'],
        'punch_type': req['punch_type'],
        'punch_time': null,
        'status': 'present',
      });
    }
    await ApiService.updateForgotPunchRequestStatus(
        req['id'].toString(), approve ? 'approved' : 'rejected');
    await _load();
    if (mounted) setState(() => _actioningId = null);
  }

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
                const StyledPageHeader(title: 'Approval queue', backTo: '/home'),
                Expanded(
                  child: _loading
                      ? const Center(
                          child: CircularProgressIndicator(color: _accentPurple),
                        )
                      : ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                          children: [
                            _buildSectionCard(
                              title: 'Leave requests',
                              emptyMessage: 'No pending leave requests.',
                              items: _leaveRequests,
                              buildItem: (r) {
                                final id = r['id']?.toString() ?? '';
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    '${r['employee_email']} — ${r['leave_date']} ${r['reason'] != null ? '(${r['reason']})' : ''}',
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _ActionChip(
                                        label: 'Approve',
                                        onPressed: _actioningId == id ? null : () => _handleLeave(id, true),
                                      ),
                                      const SizedBox(width: 8),
                                      _ActionChip(
                                        label: 'Reject',
                                        isReject: true,
                                        onPressed: _actioningId == id ? null : () => _handleLeave(id, false),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),
                            _buildSectionCard(
                              title: 'Forgot punch requests',
                              emptyMessage: 'No pending forgot punch requests.',
                              items: _forgotRequests,
                              buildItem: (r) {
                                final id = r['id']?.toString() ?? '';
                                return ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(
                                    '${r['employee_email']} — ${r['punch_date']} (${r['punch_type']}) ${r['reason'] != null ? '— ${r['reason']}' : ''}',
                                    style: const TextStyle(color: Colors.white, fontSize: 14),
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      _ActionChip(
                                        label: 'Approve',
                                        onPressed: _actioningId == id
                                            ? null
                                            : () => _handleForgotPunch(r, true),
                                      ),
                                      const SizedBox(width: 8),
                                      _ActionChip(
                                        label: 'Reject',
                                        isReject: true,
                                        onPressed: _actioningId == id
                                            ? null
                                            : () => _handleForgotPunch(r, false),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required String emptyMessage,
    required List<Map<String, dynamic>> items,
    required Widget Function(Map<String, dynamic>) buildItem,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _cardBg.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _accentPurple.withOpacity(0.4)),
            boxShadow: [
              BoxShadow(
                color: _accentPurple.withOpacity(0.1),
                blurRadius: 16,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              if (items.isEmpty)
                Text(
                  emptyMessage,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 15,
                  ),
                )
              else
                ...items.map((r) => buildItem(r)),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.label,
    required this.onPressed,
    this.isReject = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isReject;

  static const Color _accentPurple = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isReject
                ? Colors.red.withOpacity(0.25)
                : _accentPurple.withOpacity(0.3),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isReject ? Colors.red.withOpacity(0.6) : _accentPurple.withOpacity(0.6),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isReject ? Colors.red.shade200 : Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
