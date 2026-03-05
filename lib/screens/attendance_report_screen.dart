import 'dart:ui';

import 'package:flutter/material.dart';
import '../widgets/cosmic_background.dart';
import '../widgets/styled_page_header.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class AttendanceReportScreen extends StatefulWidget {
  const AttendanceReportScreen({super.key});

  @override
  State<AttendanceReportScreen> createState() => _AttendanceReportScreenState();
}

class _AttendanceReportScreenState extends State<AttendanceReportScreen> {
  static const Color _accentPurple = Color(0xFF7C4DFF);
  static const Color _cardBg = Color(0xFF16162A);

  late int _monthIndex;
  late int _year;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _monthIndex = now.month - 1;
    _year = now.year;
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
                const StyledPageHeader(title: 'Attendance report', backTo: '/home'),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    children: [
                      Row(
                        children: [
                          _buildDropdown(
                            value: _monthIndex,
                            items: List.generate(
                              12,
                              (i) => DropdownMenuItem(
                                value: i,
                                child: Text(_months[i], style: const TextStyle(color: Colors.white)),
                              ),
                            ),
                            onChanged: (v) => setState(() => _monthIndex = v ?? _monthIndex),
                          ),
                          const SizedBox(width: 20),
                          _buildDropdown(
                            value: _year,
                            items: List.generate(
                              10,
                              (i) {
                                final y = DateTime.now().year - 5 + i;
                                return DropdownMenuItem(
                                  value: y,
                                  child: Text('$y', style: const TextStyle(color: Colors.white)),
                                );
                              },
                            ),
                            onChanged: (v) => setState(() => _year = v ?? _year),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _buildMessageCard(),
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

  Widget _buildDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: _accentPurple.withOpacity(0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _accentPurple.withOpacity(0.5)),
      ),
      child: DropdownButton<T>(
        value: value,
        dropdownColor: const Color(0xFF1E1E2E),
        underline: const SizedBox(),
        icon: Icon(Icons.keyboard_arrow_down, color: Colors.white.withOpacity(0.9)),
        items: items,
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildMessageCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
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
          child: Text(
            'No attendance records for this month',
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}
