import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _loading = false;
  String? _error;
  String _role = 'user';

  static const Color _bgDark = Color(0xFF0A0612);
  static const Color _accentPurple = Color(0xFF7C4DFF);
  static const Color _accentCyan = Color(0xFF26C6DA);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final password = _passwordController.text;
    final confirm = _confirmController.text;
    if (password != confirm) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    if (password.length < 6) {
      setState(() => _error = 'Password must be at least 6 characters.');
      return;
    }
    setState(() {
      _error = null;
      _loading = true;
    });
    try {
      await context.read<AuthProvider>().register(
            name: _nameController.text.trim(),
            email: _emailController.text.trim(),
            password: password,
            confirmPassword: confirm,
            role: _role,
          );
      if (mounted) context.go('/home');
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString().replaceFirst('Exception: ', '');
          _loading = false;
        });
      }
    }
    if (mounted && _loading) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _buildCosmicBackground(),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: _buildRegisterCard(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCosmicBackground() {
    return Positioned.fill(
      child: CustomPaint(
        painter: _CosmicRegisterBackgroundPainter(),
      ),
    );
  }

  Widget _buildRegisterCard(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.06),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: _accentPurple.withOpacity(0.6),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: _accentPurple.withOpacity(0.25),
                blurRadius: 32,
                spreadRadius: -4,
              ),
              BoxShadow(
                color: _accentPurple.withOpacity(0.1),
                blurRadius: 48,
                spreadRadius: 0,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Register Now',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 28),
              if (_error != null) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.red.shade300,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
              _buildStyledField(
                controller: _nameController,
                hint: 'Name',
                icon: Icons.person_outline,
                keyboardType: TextInputType.name,
              ),
              const SizedBox(height: 14),
              _buildStyledField(
                controller: _emailController,
                hint: 'Email Address',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 14),
              _buildPasswordField(),
              const SizedBox(height: 14),
              _buildConfirmField(),
              const SizedBox(height: 14),
              _buildRoleDropdown(),
              const SizedBox(height: 28),
              _buildRegisterButton(context),
              const SizedBox(height: 20),
              _buildLoginLink(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStyledField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: _accentPurple.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _accentPurple.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accentPurple.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 15,
          ),
          prefixIcon: Icon(
            icon,
            color: _accentPurple.withOpacity(0.9),
            size: 22,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildPasswordField() {
    return Container(
      decoration: BoxDecoration(
        color: _accentPurple.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _accentPurple.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accentPurple.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextField(
        controller: _passwordController,
        obscureText: _obscurePassword,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Password',
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 15,
          ),
          prefixIcon: Icon(
            Icons.lock_outline,
            color: _accentPurple.withOpacity(0.9),
            size: 22,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: Colors.white.withOpacity(0.8),
              size: 22,
            ),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildConfirmField() {
    return Container(
      decoration: BoxDecoration(
        color: _accentPurple.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _accentPurple.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accentPurple.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: TextField(
        controller: _confirmController,
        obscureText: _obscureConfirm,
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          hintText: 'Confirm password',
          hintStyle: TextStyle(
            color: Colors.white.withOpacity(0.6),
            fontSize: 15,
          ),
          prefixIcon: Icon(
            Icons.lock_outline,
            color: _accentPurple.withOpacity(0.9),
            size: 22,
          ),
          suffixIcon: IconButton(
            icon: Icon(
              _obscureConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: Colors.white.withOpacity(0.8),
              size: 22,
            ),
            onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildRoleDropdown() {
    return Container(
      decoration: BoxDecoration(
        color: _accentPurple.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: _accentPurple.withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _accentPurple.withOpacity(0.15),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: _role,
        dropdownColor: const Color(0xFF1E1E2E),
        style: const TextStyle(color: Colors.white, fontSize: 15),
        decoration: InputDecoration(
          prefixIcon: Icon(
            Icons.person_outline,
            color: _accentPurple.withOpacity(0.9),
            size: 22,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        items: const [
          DropdownMenuItem(value: 'user', child: Text('User')),
          DropdownMenuItem(value: 'admin', child: Text('Admin')),
        ],
        onChanged: (v) => setState(() => _role = v ?? 'user'),
      ),
    );
  }

  Widget _buildRegisterButton(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _loading ? null : _submit,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: const LinearGradient(
              colors: [_accentCyan, _accentPurple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
            boxShadow: [
              BoxShadow(
                color: _accentPurple.withOpacity(0.4),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
              BoxShadow(
                color: _accentCyan.withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(-2, 0),
              ),
            ],
          ),
          child: Center(
            child: Text(
              _loading ? 'Registering...' : 'Register Now',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoginLink(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Already have an account? ',
          style: TextStyle(
            color: Colors.white.withOpacity(0.7),
            fontSize: 14,
          ),
        ),
        GestureDetector(
          onTap: () => context.go('/login'),
          child: const Text(
            'Login',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              decoration: TextDecoration.underline,
              decorationColor: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }
}

class _CosmicRegisterBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgGradient = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          const Color(0xFF0A0612),
          const Color(0xFF120820),
          const Color(0xFF0D0518),
        ],
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), bgGradient);

    final nebula1 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF7C4DFF).withOpacity(0.2),
          const Color(0xFF7C4DFF).withOpacity(0.06),
          Colors.transparent,
        ],
        stops: const [0.0, 0.4, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.2, h * 0.3), radius: w * 0.6));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), nebula1);

    final nebula2 = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFE040FB).withOpacity(0.15),
          const Color(0xFF7C4DFF).withOpacity(0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.5, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(w * 0.8, h * 0.6), radius: w * 0.5));
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), nebula2);

    final dotPaint = Paint()..color = Colors.white.withOpacity(0.2);
    for (var i = 0; i < 60; i++) {
      final x = (i * 37.3 + 11) % w;
      final y = (i * 23.7 + 17) % h;
      canvas.drawCircle(Offset(x, y), 1.5, dotPaint);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF7C4DFF).withOpacity(0.15)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final path = Path();
    path.moveTo(0, h * 0.2);
    path.quadraticBezierTo(w * 0.3, h * 0.15, w * 0.6, h * 0.25);
    path.quadraticBezierTo(w * 0.9, h * 0.3, w, h * 0.22);
    canvas.drawPath(path, linePaint);

    final path2 = Path();
    path2.moveTo(w * 0.1, h * 0.78);
    path2.quadraticBezierTo(w * 0.5, h * 0.82, w * 0.95, h * 0.72);
    canvas.drawPath(path2, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
