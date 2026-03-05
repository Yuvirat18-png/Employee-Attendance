import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppPageHeader extends StatelessWidget implements PreferredSizeWidget {
  const AppPageHeader({
    super.key,
    required this.title,
    this.backTo = '/home',
  });

  final String title;
  final String backTo;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => context.go(backTo),
      ),
      title: Text(title),
    );
  }
}
