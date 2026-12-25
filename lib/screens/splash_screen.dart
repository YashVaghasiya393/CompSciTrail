import 'package:compscitrail/screens/pupil_dashboard.dart';
import 'package:compscitrail/screens/teacher_dashboard.dart';
import 'package:flutter/material.dart';
import '../models/app_user.dart';
import '../services/auth_service.dart';

import 'admin_dashboard.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  final _auth = AuthService();
  late final AnimationController _sweepCtrl;

  @override
  void initState() {
    super.initState();
    _sweepCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
    _restoreSession();
  }

  @override
  void dispose() {
    _sweepCtrl.dispose();
    super.dispose();
  }

  Future<void> _restoreSession() async {
    await Future.delayed(const Duration(milliseconds: 1200));
    final firebaseUser = _auth.currentUser;

    if (firebaseUser == null) {
      _goTo(const LoginScreen());
      return;
    }

    try {
      final profile = await _auth.fetchProfile(firebaseUser.uid);
      _routeByRole(profile);
    } on AuthException catch (e) {
      _goTo(LoginScreen(initialError: e.message));
    } catch (_) {
      _goTo(const LoginScreen(initialError: 'Could not restore session.'));
    }
  }

  void _routeByRole(AppUser user) {
    final dest = switch (user.role) {
      UserRole.admin => AdminDashboard(user: user),
      UserRole.teacher => TeacherDashboard(user: user),
      UserRole.pupil => PupilDashboard(user: user),
    };
    _goTo(dest);
  }

  void _goTo(Widget screen) {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => screen),
          (_) => false,
    );
  }




  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {

            // Get screen width
            double width = size.maxWidth;

            return Padding(
              padding: const EdgeInsets.all(20),

              child: Column(
                children: [

                  // Center content
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // Logo
                          Container(
                            width: width * 0.20,
                            height: width * 0.20,

                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              border: Border.all(
                                color: const Color(0xFFE2E8F0),
                              ),
                            ),

                            child: Center(
                              child: CustomPaint(
                                size: Size(
                                  width * 0.11,
                                  width * 0.11,
                                ),
                                painter: const _TrailMarkPainter(),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // App name
                          Text(
                            'CompSciTrail',
                            style: TextStyle(
                              fontSize: width * 0.075,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF1E3A8A),
                            ),
                          ),

                          const SizedBox(height: 5),

                          // Subtitle
                          Text(
                            'UK Computing Science Toolkit',
                            style: TextStyle(
                              fontSize: width * 0.038,
                              color: const Color(0xFF475569),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }



}

/// Exact Flutter port of the Stitch AI geometric trail/node SVG mark.
class _TrailMarkPainter extends CustomPainter {
  const _TrailMarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 36.0;
    final sy = size.height / 36.0;
    canvas.scale(sx, sy);

    // Secondary branch path (#CBD5E1)
    final branchPaint = Paint()
      ..color = const Color(0xFFCBD5E1)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(9, 13.5), const Offset(14, 13.5), branchPaint);

    // Primary trail path (#1E3A8A)
    final mainPath = Path()
      ..moveTo(9, 26.5)
      ..lineTo(16.5, 26.5)
      ..arcToPoint(const Offset(18.5, 24.5), radius: const Radius.circular(2), clockwise: false)
      ..lineTo(18.5, 11.5)
      ..arcToPoint(const Offset(20.5, 9.5), radius: const Radius.circular(2), clockwise: true)
      ..lineTo(27, 9.5);

    final mainPaint = Paint()
      ..color = const Color(0xFF1E3A8A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(mainPath, mainPaint);

    // Origin node (white fill, #1E3A8A stroke)
    canvas.drawCircle(const Offset(9, 26.5), 3.0, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(9, 26.5),
      3.0,
      Paint()
        ..color = const Color(0xFF1E3A8A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Branch node (white fill, #94A3B8 stroke)
    canvas.drawCircle(const Offset(9, 13.5), 2.25, Paint()..color = Colors.white);
    canvas.drawCircle(
      const Offset(9, 13.5),
      2.25,
      Paint()
        ..color = const Color(0xFF94A3B8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.75,
    );

    // Active destination node (#0D9488)
    canvas.drawCircle(const Offset(27, 9.5), 3.25, Paint()..color = const Color(0xFF0D9488));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}