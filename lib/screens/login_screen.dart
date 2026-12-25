import 'package:compscitrail/screens/pupil_dashboard.dart';
import 'package:compscitrail/screens/register_screen.dart';
import 'package:compscitrail/screens/reset_password_screen.dart';
import 'package:compscitrail/screens/teacher_dashboard.dart';
import 'package:compscitrail/services/auth_service.dart';
import 'package:flutter/material.dart';

import '../models/app_user.dart';
import 'admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
  final String? initialError;

  const LoginScreen({super.key, this.initialError});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final email = TextEditingController();
  final password = TextEditingController();
  final _auth = AuthService();
  bool _loading = false;
  bool _obscure = true;
  String? _error;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _error = widget.initialError;
  }
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    final e = email.text.trim();
    final p = password.text;
    if(e.isEmpty || !e.contains("@") || p.isEmpty){
      setState(() {
        _error = "Enter a valid email address and password.";
        return;
      });
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = await _auth.signIn(e, p);
      if (!mounted) return;
      final dest = switch (user.role) {
        UserRole.admin => AdminDashboard(user: user),
        UserRole.teacher => TeacherDashboard(user: user),
        UserRole.pupil => PupilDashboard(user: user),
      };
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => dest),
            (_) => false,
      );
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Unable to sign in. Check your connection.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 420,
              ),

              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: const Center(
                            child: CustomPaint(
                              size: Size(24, 24),
                              painter: _CompactTrailMarkPainter(),
                            ),
                          ),
                        ),

                        const SizedBox(width: 12),

                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'CompSciTrail',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E3A8A),
                              ),
                            ),
                            Text(
                              'UK Computing Science Toolkit',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF475569),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 40),
                    const Text(
                      'Sign in',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      'Access your Scotland Computing Science workspace',
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF475569),
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (_error != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: const Color(0xFFFECACA),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Color(0xFFDC2626),
                            ),

                            const SizedBox(width: 8),

                            Expanded(
                              child: Text(
                                _error!,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF991B1B),
                                ),
                              ),
                            ),

                            IconButton(
                              onPressed: () {
                                setState(() {
                                  _error = null;
                                });
                              },
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: Color(0xFFDC2626),
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                    const Text(
                      'Email address',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      enabled: !_loading,
                      decoration: _inputDecoration(
                        hint: 'name@school.sch.uk',
                        prefixIcon: const Icon(Icons.mail_outline),
                      ),
                    ),

                    const SizedBox(height: 16),
                    const Text(
                      'Password',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                    const SizedBox(height: 6),

                    TextField(
                      controller: password,
                      obscureText: _obscure,
                      textInputAction: TextInputAction.done,
                      enabled: !_loading,
                      onSubmitted: (_) => _submit(),
                      decoration: _inputDecoration(
                        hint: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () {
                            setState(() {
                              _obscure = !_obscure;
                            });
                          },
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _loading
                            ? null
                            : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                              const ResetPasswordScreen(),
                            ),
                          );
                        },
                        child: const Text('Forgot password?'),
                      ),
                    ),

                    const SizedBox(height: 12),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1E3A8A),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _loading
                            ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                            : const Text(
                          'Sign in',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    const Divider(
                      color: Color(0xFFE2E8F0),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'New teacher? ',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFF475569),
                          ),
                        ),

                        GestureDetector(
                          onTap: _loading
                              ? null
                              : () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                const RegisterScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Create an account',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1E3A8A),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Pupil and admin accounts are provisioned separately.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF475569),
                      ),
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
InputDecoration _inputDecoration({
  required String hint,
  Widget? prefixIcon,
  Widget? suffixIcon,
}){
  return InputDecoration(
    hintText: hint,
    hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    isDense: true,
    contentPadding: EdgeInsets.symmetric(horizontal: 14,vertical: 13),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: Color(0xFFE2E8F0)),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFE2E8F0)),
      borderRadius: BorderRadius.circular(10)
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: BorderSide(color: Color(0xFFE2E8F0)),
      borderRadius: BorderRadius.circular(10)
    )
  );
}

class _CompactTrailMarkPainter extends CustomPainter {
  const _CompactTrailMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36.0, size.height / 36.0);

    canvas.drawLine(
      const Offset(9, 13.5),
      const Offset(14, 13.5),
      Paint()
        ..color = const Color(0xFFCBD5E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.25
        ..strokeCap = StrokeCap.round,
    );

    final mainPath = Path()
      ..moveTo(9, 26.5)
      ..lineTo(16.5, 26.5)
      ..arcToPoint(const Offset(18.5, 24.5),
          radius: const Radius.circular(2), clockwise: false)
      ..lineTo(18.5, 11.5)
      ..arcToPoint(const Offset(20.5, 9.5),
          radius: const Radius.circular(2), clockwise: true)
      ..lineTo(27, 9.5);

    canvas.drawPath(
      mainPath,
      Paint()
        ..color = const Color(0xFF1E3A8A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.25
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(const Offset(9, 26.5), 3.0, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(9, 26.5),
      3.0,
      Paint()
        ..color = const Color(0xFF1E3A8A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.25,
    );

    canvas.drawCircle(const Offset(9, 13.5), 2.25, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(9, 13.5),
      2.25,
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    canvas.drawCircle(
      const Offset(27, 9.5),
      3.25,
      Paint()..color = const Color(0xFF0D9488),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}