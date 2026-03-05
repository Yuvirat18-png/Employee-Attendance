import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_page_header.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  int _month = DateTime.now().month - 1;
  int _year = DateTime.now().year;
  Map<String, String?> _dayStatus = {};
  List<String> _lateDates = [];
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
    final start = DateTime(_year, _month + 1, 1);
    final end = DateTime(_year, _month + 2, 0);
    final startStr = _dateStr(start);
    final endStr = _dateStr(end);
    final todayStr = _dateStr(DateTime.now());

    final punches = await ApiService.getAttendanceForMonth(
        email, startStr, endStr);
    final leaveRes = await ApiService.getApprovedLeaveInRange(
        email, startStr, endStr);
    final forgotRes = await ApiService.getPendingForgotPunchInRange(
        email, startStr, endStr);

    final leaveDates = leaveRes.map((r) => r['leave_date'] as String?).whereType<String>().toSet();
    final pendingForgot = forgotRes.map((r) => r['punch_date'] as String?).whereType<String>().toSet();

    final byDate = <String, Map<String, bool>>{};
    for (final p in punches) {
      final d = p['punch_date'] as String?;
      if (d == null) continue;
      byDate.putIfAbsent(d, () => {'morning': false, 'evening': false});
      final t = p['punch_type'] as String?;
      if (t == 'morning') byDate[d]!['morning'] = true;
      if (t == 'evening') byDate[d]!['evening'] = true;
    }

    final statusByDate = <String, String>{};
    final lateSet = <String>{};
    for (final p in punches) {
      if (p['is_late'] == true) {
        final d = p['punch_date'] as String?;
        if (d != null) lateSet.add(d);
      }
    }

    final daysInMonth = end.day;
    for (var d = 1; d <= daysInMonth; d++) {
      final dateStr =
          '$_year-${(_month + 1).toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      if (leaveDates.contains(dateStr)) {
        statusByDate[dateStr] = 'leave';
        continue;
      }
      final p = byDate[dateStr];
      final hasMorning = p?['morning'] ?? false;
      final hasEvening = p?['evening'] ?? false;
      if (hasMorning && hasEvening) {
        statusByDate[dateStr] = 'full';
      } else if (hasMorning || hasEvening) {
        statusByDate[dateStr] =
            pendingForgot.contains(dateStr) ? 'pending' : 'half';
      } else if (dateStr.compareTo(todayStr) < 0) {
        statusByDate[dateStr] = 'absent';
      }
    }

    if (mounted) {
      setState(() {
        _dayStatus = statusByDate;
        _lateDates = lateSet.toList()..sort();
        _loading = false;
      });
    }
  }

  String _dateStr(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final firstDay = DateTime(_year, _month + 1, 1).weekday % 7;
    final daysInMonth = DateTime(_year, _month + 2, 0).day;
    final prevMonthDays = DateTime(_year, _month, 0).day;
    final cells = <Widget>[];
    for (var i = 0; i < firstDay; i++) {
      cells.add(_CalendarCell(
        date: prevMonthDays - firstDay + i + 1,
        status: null,
        isCurrentMonth: false,
      ));
    }
    for (var d = 1; d <= daysInMonth; d++) {
      final dateStr =
          '$_year-${(_month + 1).toString().padLeft(2, '0')}-${d.toString().padLeft(2, '0')}';
      cells.add(_CalendarCell(
        date: d,
        status: _dayStatus[dateStr],
        isCurrentMonth: true,
      ));
    }
    const totalCells = 42;
    for (var i = cells.length; i < totalCells; i++) {
      cells.add(_CalendarCell(date: i - cells.length + 1, status: null, isCurrentMonth: false));
    }

    return Scaffold(
      appBar: const AppPageHeader(title: 'Attendance'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              DropdownButton<int>(
                value: _month,
                items: List.generate(
                  12,
                  (i) => DropdownMenuItem(value: i, child: Text(_months[i])),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _month = v);
                  _load();
                },
              ),
              const SizedBox(width: 16),
              DropdownButton<int>(
                value: _year,
                items: List.generate(
                  5,
                  (i) => DropdownMenuItem(
                    value: now.year - 2 + i,
                    child: Text('${now.year - 2 + i}'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _year = v);
                  _load();
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              _LegendChip(label: 'Full day', color: Colors.green),
              _LegendChip(label: 'Half day', color: Colors.orange),
              _LegendChip(label: 'Absent', color: Colors.red),
              _LegendChip(label: 'Leave', color: Colors.blue),
              _LegendChip(label: 'Pending', color: Colors.amber),
            ],
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 7,
              children: [
                ...['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                    .map((d) => Center(child: Text(d, style: const TextStyle(fontSize: 12)))),
                ...cells,
              ],
            ),
          if (_lateDates.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text('Late mark dates: ${_lateDates.join(', ')}'),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              TextButton(
                onPressed: () => context.go('/home/apply-leave'),
                child: const Text('Apply for Leave'),
              ),
              TextButton(
                onPressed: () => context.go('/home/forgot-punch'),
                child: const Text('Request Forgot Punch'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendChip extends StatelessWidget {
  const _LegendChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: color.withOpacity(0.3),
    );
  }
}

class _CalendarCell extends StatelessWidget {
  const _CalendarCell({
    required this.date,
    required this.status,
    required this.isCurrentMonth,
  });

  final int date;
  final String? status;
  final bool isCurrentMonth;

  @override
  Widget build(BuildContext context) {
    Color? bg;
    if (status == 'full') bg = Colors.green;
    if (status == 'half') bg = Colors.orange;
    if (status == 'absent') bg = Colors.red;
    if (status == 'leave') bg = Colors.blue;
    if (status == 'pending') bg = Colors.amber;
    return Container(
      margin: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: bg?.withOpacity(0.3) ?? (isCurrentMonth ? null : Colors.grey.withOpacity(0.2)),
        border: Border.all(color: Colors.grey.shade700),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Center(
        child: Text(
          '$date',
          style: TextStyle(
            color: isCurrentMonth ? null : Colors.grey,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
