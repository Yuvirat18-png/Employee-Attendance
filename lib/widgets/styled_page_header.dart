import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Header row for admin sub-pages: back button + title, matching cosmic theme.
class StyledPageHeader extends StatelessWidget {
  const StyledPageHeader({
    super.key,
    required this.title,
    this.backTo = '/home',
  });

  final String title;
  final String backTo;

  static const Color _accentPurple = Color(0xFF7C4DFF);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 16, 16),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            color: Colors.white,
            onPressed: () => context.go(backTo),
          ),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
