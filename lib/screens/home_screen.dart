import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _bgDark = Color(0xFF0A0A0F);
  static const Color _cardBg = Color(0xFF16162A);
  static const Color _accentPurple = Color(0xFF7C4DFF);
  static const Color _accentPurpleLight = Color(0xFFB388FF);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isAdmin = auth.isAdmin;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _bgDark,
              Color(0xFF0D0D18),
              Color(0xFF0A0A12),
            ],
          ),
        ),
        child: Stack(
          children: [
            _buildGlowBackground(),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                children: [
                  _buildHeader(context, isAdmin),
                  const SizedBox(height: 24),
                  _buildProfileCard(context, auth, isAdmin),
                  const SizedBox(height: 28),
                  Text(
                    isAdmin ? 'Main Menu' : 'Menu',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 12),
                  if (isAdmin) ..._adminTiles(context) else ..._employeeTiles(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGlowBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _GlowBackgroundPainter(),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, bool isAdmin) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          isAdmin ? 'Admin Dashboard' : 'Dashboard',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_outlined, color: Colors.white),
          onPressed: () {},
        ),
      ],
    );
  }

  Widget _buildProfileCard(BuildContext context, AuthProvider auth, bool isAdmin) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _cardBg.withOpacity(0.85),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _accentPurple.withOpacity(0.5),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: _accentPurple.withOpacity(0.15),
                blurRadius: 24,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: _accentPurple,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(
                      (auth.userName?.isNotEmpty == true)
                          ? (auth.userName!.substring(0, 1).toUpperCase())
                          : 'A',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Icon(
                        Icons.person,
                        size: 14,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAdmin ? 'Admin' : 'Employee',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      auth.userEmail ?? '',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    await auth.logout();
                    if (context.mounted) context.go('/login');
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: _accentPurple.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _accentPurple.withOpacity(0.6),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: _accentPurple.withOpacity(0.2),
                          blurRadius: 12,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Logout',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.chevron_right, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _employeeTiles(BuildContext context) {
    return [
      _DashboardTile(
        title: 'Profile',
        subtitle: 'View your employee details',
        icon: Icons.person,
        onTap: () => context.go('/home/profile'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
      _DashboardTile(
        title: 'Attendance',
        subtitle: 'View monthly attendance calendar',
        icon: Icons.calendar_today,
        onTap: () => context.go('/home/my-attendance'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
      _DashboardTile(
        title: 'Salary Details',
        subtitle: 'View salary breakdown and slips',
        icon: Icons.attach_money,
        onTap: () => context.go('/home/salary-details'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
      _DashboardTile(
        title: 'Mark Attendance',
        subtitle: 'Punch in with location and selfie',
        icon: Icons.check_circle,
        onTap: () => context.go('/home/mark-attendance'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
    ];
  }

  List<Widget> _adminTiles(BuildContext context) {
    return [
      _DashboardTile(
        title: 'Employee Management',
        subtitle: 'Add, edit, remove employees',
        icon: Icons.people,
        onTap: () => context.go('/home/employees'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
      _DashboardTile(
        title: 'Attendance Report',
        subtitle: 'View monthly attendance',
        icon: Icons.calendar_today,
        onTap: () => context.go('/home/attendance'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
      _DashboardTile(
        title: 'Approval Queue',
        subtitle: 'Leave & forgot punch requests',
        icon: Icons.check_circle,
        onTap: () => context.go('/home/approvals'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
      _DashboardTile(
        title: 'Salary Report',
        subtitle: 'View and recalculate salary',
        icon: Icons.attach_money,
        onTap: () => context.go('/home/salary'),
        accentColor: _accentPurple,
        cardBg: _cardBg,
      ),
    ];
  }
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    required this.accentColor,
    required this.cardBg,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color accentColor;
  final Color cardBg;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardBg.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: accentColor.withOpacity(0.4),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: accentColor.withOpacity(0.12),
                      blurRadius: 16,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accentColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: accentColor.withOpacity(0.4),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(icon, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.white.withOpacity(0.65),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      color: Colors.white.withOpacity(0.8),
                      size: 24,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlowBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final purpleGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF7C4DFF).withOpacity(0.08),
          const Color(0xFF7C4DFF).withOpacity(0.02),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromLTWH(0, 0, size.width * 0.8, size.height * 0.5));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), purpleGlow);

    final blueGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF448AFF).withOpacity(0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 1.0],
      ).createShader(Rect.fromLTWH(size.width * 0.5, size.height * 0.4, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), blueGlow);

    final dotPaint = Paint()..color = Colors.white.withOpacity(0.15);
    final rng = 42.0;
    for (var i = 0; i < 40; i++) {
      final x = (i * 31.7 + rng) % size.width;
      final y = (i * 19.3 + rng) % size.height;
      canvas.drawCircle(Offset(x, y), 1.2, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
