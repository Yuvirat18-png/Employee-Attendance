import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../widgets/app_page_header.dart';

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class SalaryDetailsScreen extends StatefulWidget {
  const SalaryDetailsScreen({super.key});

  @override
  State<SalaryDetailsScreen> createState() => _SalaryDetailsScreenState();
}

class _SalaryDetailsScreenState extends State<SalaryDetailsScreen> {
  int _month = DateTime.now().month - 1;
  int _year = DateTime.now().year;
  Map<String, dynamic>? _slip;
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
    final monthStr = (_month + 1).toString().padLeft(2, '0');
    final slip = await ApiService.getSalarySlip(email, _year, monthStr);
    if (mounted) {
      setState(() {
        _slip = slip;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final slip = _slip;
    return Scaffold(
      appBar: const AppPageHeader(title: 'Salary Details'),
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
                    value: DateTime.now().year - 2 + i,
                    child: Text('${DateTime.now().year - 2 + i}'),
                  ),
                ),
                onChanged: (v) {
                  if (v != null) setState(() => _year = v);
                  _load();
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_loading)
            const Center(child: CircularProgressIndicator())
          else if (slip == null)
            const Text('No salary record for this month.')
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '${_months[_month]} $_year',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 16),
                    _row('Basic / Gross',
                        '\$${((slip['gross'] ?? slip['basic'] ?? 0) as num).toDouble().toStringAsFixed(2)}'),
                    if (slip['allowances'] != null)
                      _row('Allowances',
                          '\$${(slip['allowances'] as num).toStringAsFixed(2)}'),
                    if (slip['deductions'] != null)
                      _row('Deductions',
                          '-\$${(slip['deductions'] as num).toStringAsFixed(2)}'),
                    _row(
                        'Total Salary',
                        '\$${((slip['total'] ?? slip['gross'] ?? slip['basic'] ?? 0) as num).toDouble().toStringAsFixed(2)}'),
                    if (slip['slip_url'] != null && slip['slip_url'].toString().isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 16),
                        child: OutlinedButton.icon(
                          icon: const Icon(Icons.download),
                          label: const Text('Download slip (PDF)'),
                          onPressed: () {
                            // open URL
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label), Text(value)],
      ),
    );
  }
}
