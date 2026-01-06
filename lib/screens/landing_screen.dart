import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'home_screen.dart';
import 'name_input_screen.dart';

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _slideAnimation;
  final StorageService _storage = StorageService();

  // Light theme colors (matching original design)
  static const Color _backgroundColor = Color(0xFF3D6B7C);
  static const Color _cardColor = Colors.white;
  static const Color _accentColor = Color(0xFF3D6B7C);
  static const Color _iconCircleColor = Color(0xFFE8ECEF);

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<double>(begin: 50.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.3, 0.8, curve: Curves.easeOut),
      ),
    );

    _controller.forward();

    // Navigate after delay based on first time user
    Future.delayed(const Duration(milliseconds: 5500), () {
      if (mounted) {
        final isFirstTime = _storage.isFirstTimeUser();
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) =>
                isFirstTime ? const NameInputScreen() : const HomeScreen(),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
            transitionDuration: const Duration(milliseconds: 500),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: Transform.scale(
                scale: _scaleAnimation.value,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      const Spacer(flex: 2),

                      // Sunbula Icon in circle
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: _iconCircleColor,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Center(
                          child: _buildSunbulaIcon(),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // App name - سُنبُلة
                      const Text(
                        'سُنبُلة',
                        style: TextStyle(
                          fontSize: 44,
                          fontWeight: FontWeight.w600,
                          color: Color.fromARGB(255, 255, 255, 255),
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Subtitle
                      const Text(
                        'تطبيق للتذكير بالصدقة والزكاة',
                        style: TextStyle(
                          fontSize: 15,
                          color: Color.fromARGB(255, 255, 255, 255),
                          fontWeight: FontWeight.w400,
                        ),
                      ),

                      const SizedBox(height: 32),

                      // Ayah card - moved up closer
                      Transform.translate(
                        offset: Offset(0, _slideAnimation.value),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 24),
                          decoration: BoxDecoration(
                            color: _cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Colors.grey.withValues(alpha: 0.2),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Ayah text
                              Text(
                                '﴿مَّثَلُ الَّذِينَ يُنفِقُونَ أَمْوَالَهُمْ فِي سَبِيلِ اللَّهِ كَمَثَلِ حَبَّةٍ أَنبَتَتْ سَبْعَ سَنَابِلَ فِي كُلِّ سُنبُلَةٍ مِّائَةُ حَبَّةٍ ۗوَاللَّهُ يُضَاعِفُ لِمَن يَشَاءُ ۗوَاللَّهُ وَاسِعٌ عَلِيمٌ﴾',
                                textAlign: TextAlign.center,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: 17,
                                  color: Colors.grey[700],
                                  fontWeight: FontWeight.w500,
                                  height: 1.8,
                                ),
                              ),

                              const SizedBox(height: 12),

                              // Surah Reference
                              Text(
                                'سورة البقرة - آية ٢٦١',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(flex: 3),

                      // Loading indicator
                      Padding(
                        padding: const EdgeInsets.only(bottom: 40),
                        child: SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              _accentColor.withValues(alpha: 0.5),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // Custom Sunbula (wheat) icon
  Widget _buildSunbulaIcon() {
    return CustomPaint(
      size: const Size(60, 70),
      painter: _SunbulaPainter(color: _accentColor),
    );
  }
}

// Custom painter for the Sunbula (wheat) icon
class _SunbulaPainter extends CustomPainter {
  final Color color;

  _SunbulaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final centerX = size.width / 2;

    // Draw the stem
    canvas.drawLine(
      Offset(centerX, size.height * 0.35),
      Offset(centerX, size.height),
      strokePaint,
    );

    // Draw leaves on the stem
    final leafPath1 = Path()
      ..moveTo(centerX, size.height * 0.65)
      ..quadraticBezierTo(
        centerX - 15,
        size.height * 0.55,
        centerX - 12,
        size.height * 0.50,
      );
    canvas.drawPath(leafPath1, strokePaint);

    final leafPath2 = Path()
      ..moveTo(centerX, size.height * 0.65)
      ..quadraticBezierTo(
        centerX + 15,
        size.height * 0.55,
        centerX + 12,
        size.height * 0.50,
      );
    canvas.drawPath(leafPath2, strokePaint);

    // Draw wheat grains (5 grains in a pattern)
    const grainWidth = 8.0;
    const grainHeight = 14.0;

    // Center grain (top)
    _drawGrain(
        canvas, paint, centerX, size.height * 0.08, grainWidth, grainHeight);

    // Left grains
    _drawGrain(canvas, paint, centerX - 12, size.height * 0.15, grainWidth,
        grainHeight,
        angle: -0.3);
    _drawGrain(canvas, paint, centerX - 10, size.height * 0.28, grainWidth,
        grainHeight,
        angle: -0.2);

    // Right grains
    _drawGrain(canvas, paint, centerX + 12, size.height * 0.15, grainWidth,
        grainHeight,
        angle: 0.3);
    _drawGrain(canvas, paint, centerX + 10, size.height * 0.28, grainWidth,
        grainHeight,
        angle: 0.2);
  }

  void _drawGrain(Canvas canvas, Paint paint, double x, double y, double width,
      double height,
      {double angle = 0}) {
    canvas.save();
    canvas.translate(x, y);
    canvas.rotate(angle);

    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      Radius.circular(width / 2),
    );
    canvas.drawRRect(rect, paint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
