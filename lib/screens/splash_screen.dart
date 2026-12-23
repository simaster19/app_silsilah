import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'home.dart';

class SplashScreen extends StatefulWidget {
  final bool autoNavigate;
  final Duration duration;

  const SplashScreen({
    super.key,
    this.autoNavigate = true,
    this.duration = const Duration(milliseconds: 2600),
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _treeProgress;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  Timer? _navTimer;
  Timer? _statusTimer;
  bool _navigated = false;
  int _statusIndex = 0;

  static const List<String> _statusMessages = [
    'Menyiapkan basis data lokal...',
    'Menghubungkan pohon silsilah...',
    'Siap digunakan',
  ];

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1650),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat(reverse: true);

    _logoScale = Tween<double>(begin: 0.78, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );

    _treeProgress = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.15, 0.80, curve: Curves.easeInOutCubic),
    );

    _textFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.45, 0.92, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.45, 0.95, curve: Curves.easeOutCubic),
      ),
    );

    _introController.forward();

    if (widget.autoNavigate) {
      final stepMs = (widget.duration.inMilliseconds / _statusMessages.length)
          .round()
          .clamp(350, 1200);
      _statusTimer = Timer.periodic(Duration(milliseconds: stepMs), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        if (_statusIndex < _statusMessages.length - 1) {
          setState(() => _statusIndex++);
        } else {
          timer.cancel();
        }
      });

      _navTimer = Timer(widget.duration, _goToHome);
    }
  }

  void _goToHome() {
    if (!mounted || _navigated) return;
    _navigated = true;
    _navTimer?.cancel();
    _statusTimer?.cancel();

    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 520),
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.03),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _statusTimer?.cancel();
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgBlack,
      body: GestureDetector(
        onTap: _goToHome,
        behavior: HitTestBehavior.opaque,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Lapisan latar belakang ambient glow halus
            AnimatedBuilder(
              animation: _pulseController,
              builder: (context, _) {
                final t = _pulseController.value;
                return CustomPaint(
                  painter: _SplashBackgroundPainter(pulse: t),
                );
              },
            ),

            // Konten utama splash screen
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(
                  children: [
                    // Tombol lewati halus di kanan atas
                    Align(
                      alignment: Alignment.centerRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: TextButton.icon(
                          onPressed: _goToHome,
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.textSecondary,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(
                                color: AppColors.borderSubtle
                                    .withValues(alpha: 0.7),
                              ),
                            ),
                            backgroundColor:
                                AppColors.surfaceCard.withValues(alpha: 0.6),
                          ),
                          icon: const Text(
                            'Lewati',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          label: const Icon(Icons.arrow_forward_rounded, size: 14),
                        ),
                      ),
                    ),

                    const Spacer(flex: 3),

                    // Emblem pohon silsilah modern
                    FadeTransition(
                      opacity: _logoFade,
                      child: ScaleTransition(
                        scale: _logoScale,
                        child: AnimatedBuilder(
                          animation: Listenable.merge([
                            _treeProgress,
                            _pulseController,
                          ]),
                          builder: (context, _) {
                            return SizedBox(
                              width: 148,
                              height: 148,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Halo ring berdenyut lembut
                                  Transform.scale(
                                    scale: 1.0 + (_pulseController.value * 0.06),
                                    child: Container(
                                      width: 138,
                                      height: 138,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: AppColors.accentMint.withValues(
                                            alpha: 0.14 +
                                                _pulseController.value * 0.08,
                                          ),
                                          width: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Kontainer kaca emblem
                                  Container(
                                    width: 112,
                                    height: 112,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(32),
                                      gradient: const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          AppColors.heroTeal,
                                          AppColors.heroEmerald,
                                          Color(0xFF0A1614),
                                        ],
                                      ),
                                      border: Border.all(
                                        color: AppColors.accentMint
                                            .withValues(alpha: 0.42),
                                        width: 1.2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.accentMint
                                              .withValues(alpha: 0.18),
                                          blurRadius: 34,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    child: CustomPaint(
                                      painter: _FamilyTreeEmblemPainter(
                                        progress: _treeProgress.value,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 28),

                    // Identitas aplikasi
                    FadeTransition(
                      opacity: _textFade,
                      child: SlideTransition(
                        position: _textSlide,
                        child: Column(
                          children: [
                            ShaderMask(
                              shaderCallback: (bounds) => const LinearGradient(
                                colors: [
                                  AppColors.textPrimary,
                                  Color(0xFFA7F3D0),
                                ],
                              ).createShader(bounds),
                              child: const Text(
                                'APPKU',
                                style: TextStyle(
                                  fontSize: 38,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 7,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentMint
                                    .withValues(alpha: 0.10),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.accentMint
                                      .withValues(alpha: 0.25),
                                ),
                              ),
                              child: const Text(
                                'SILSILAH KELUARGA',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 2.2,
                                  color: AppColors.accentMint,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            const Text(
                              'Merajut cerita, relasi, dan kenangan\nlintas generasi dalam satu tempat.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.55,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(flex: 4),

                    // Indikator progres pemuatan halus
                    FadeTransition(
                      opacity: _textFade,
                      child: Column(
                        children: [
                          SizedBox(
                            width: 196,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: AnimatedBuilder(
                                animation: _introController,
                                builder: (context, _) {
                                  final v = (_introController.value * 0.65) +
                                      (_statusIndex /
                                              (_statusMessages.length - 1)) *
                                          0.35;
                                  return LinearProgressIndicator(
                                    value: v.clamp(0.15, 1.0),
                                    minHeight: 4,
                                    backgroundColor: AppColors.surfaceElevated,
                                    valueColor:
                                        const AlwaysStoppedAnimation<Color>(
                                      AppColors.accentMint,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            child: Text(
                              _statusMessages[_statusIndex],
                              key: ValueKey(_statusIndex),
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: BorderRadius.circular(24),
                              border:
                                  Border.all(color: AppColors.borderSubtle),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(
                                  Icons.shield_outlined,
                                  size: 14,
                                  color: AppColors.accentMint,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'v1.0.0  •  Penyimpanan Lokal & Aman',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.textMuted,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashBackgroundPainter extends CustomPainter {
  final double pulse;

  _SplashBackgroundPainter({required this.pulse});

  @override
  void paint(Canvas canvas, Size size) {
    final centerTop = Offset(size.width * 0.5, size.height * 0.26);
    final topGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.heroTeal.withValues(alpha: 0.34 + pulse * 0.08),
          AppColors.heroEmerald.withValues(alpha: 0.14),
          Colors.transparent,
        ],
        stops: const [0.0, 0.45, 1.0],
      ).createShader(
        Rect.fromCircle(center: centerTop, radius: size.width * 0.85),
      );
    canvas.drawRect(Offset.zero & size, topGlow);

    final bottomGlowCenter = Offset(size.width * 0.85, size.height * 0.88);
    final bottomGlow = Paint()
      ..shader = RadialGradient(
        colors: [
          AppColors.heroEmerald.withValues(alpha: 0.22 + (1 - pulse) * 0.06),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(center: bottomGlowCenter, radius: size.width * 0.65),
      );
    canvas.drawRect(Offset.zero & size, bottomGlow);

    // Pola titik halus seperti peta konstelasi keluarga
    final dotPaint = Paint()
      ..color = AppColors.borderSubtle.withValues(alpha: 0.38);
    const spacing = 36.0;
    for (double y = 24; y < size.height; y += spacing) {
      for (double x = 20; x < size.width; x += spacing) {
        final dist = (Offset(x, y) - centerTop).distance;
        if (dist < size.width * 0.9) {
          final opacity = (1.0 - dist / (size.width * 0.9)).clamp(0.0, 1.0);
          dotPaint.color = AppColors.accentMint.withValues(alpha: 0.08 * opacity);
          canvas.drawCircle(Offset(x, y), 1.15, dotPaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SplashBackgroundPainter oldDelegate) =>
      oldDelegate.pulse != pulse;
}

class _FamilyTreeEmblemPainter extends CustomPainter {
  final double progress;

  _FamilyTreeEmblemPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final root = Offset(w * 0.50, h * 0.25);
    final midLeft = Offset(w * 0.28, h * 0.54);
    final midRight = Offset(w * 0.72, h * 0.54);
    final leaf1 = Offset(w * 0.22, h * 0.78);
    final leaf2 = Offset(w * 0.50, h * 0.78);
    final leaf3 = Offset(w * 0.78, h * 0.78);

    final linePaint = Paint()
      ..color = AppColors.textPrimary.withValues(alpha: 0.85)
      ..strokeWidth = 2.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final accentLinePaint = Paint()
      ..color = AppColors.accentMint.withValues(alpha: 0.9)
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final p1 = (progress / 0.5).clamp(0.0, 1.0);
    final p2 = ((progress - 0.35) / 0.55).clamp(0.0, 1.0);

    // Cabang generasi 1 -> 2
    void drawBranch(Offset a, Offset b, double t, Paint paint) {
      if (t <= 0) return;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..cubicTo(
          a.dx,
          (a.dy + b.dy) * 0.5,
          b.dx,
          (a.dy + b.dy) * 0.5,
          b.dx,
          b.dy,
        );
      for (final metric in path.computeMetrics()) {
        final extract = metric.extractPath(0, metric.length * t);
        canvas.drawPath(extract, paint);
      }
    }

    drawBranch(root, midLeft, p1, linePaint);
    drawBranch(root, midRight, p1, linePaint);
    // Garis penghubung pasangan horizontal halus
    if (p1 > 0.75) {
      final pairT = ((p1 - 0.75) / 0.25).clamp(0.0, 1.0);
      final midY = midLeft.dy;
      final startX = midLeft.dx + 9;
      final endX = startX + (midRight.dx - 9 - startX) * pairT;
      canvas.drawLine(
        Offset(startX, midY),
        Offset(endX, midY),
        Paint()
          ..color = AppColors.accentRose.withValues(alpha: 0.75)
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round,
      );
    }

    // Cabang generasi 2 -> 3
    drawBranch(midLeft, leaf1, p2, accentLinePaint);
    drawBranch(midLeft, leaf2, p2, accentLinePaint);
    drawBranch(midRight, leaf2, p2, accentLinePaint);
    drawBranch(midRight, leaf3, p2, accentLinePaint);

    // Gambar titik simpul anggota keluarga
    void drawNode(Offset center, double radius, Color color, double scale) {
      if (scale <= 0) return;
      final r = radius * scale;
      canvas.drawCircle(
        center,
        r + 3.2,
        Paint()..color = color.withValues(alpha: 0.22),
      );
      canvas.drawCircle(center, r, Paint()..color = color);
      canvas.drawCircle(
        center,
        math.max(0.0, r * 0.36),
        Paint()..color = AppColors.bgBlack.withValues(alpha: 0.55),
      );
    }

    final rootScale = (progress / 0.25).clamp(0.0, 1.0);
    final midScale = ((progress - 0.28) / 0.3).clamp(0.0, 1.0);
    final leafScale = ((progress - 0.62) / 0.38).clamp(0.0, 1.0);

    drawNode(root, 10.0, AppColors.accentMint, rootScale);
    drawNode(midLeft, 8.2, AppColors.accentSky, midScale);
    drawNode(midRight, 8.2, AppColors.accentRose, midScale);
    drawNode(leaf1, 6.4, AppColors.textPrimary, leafScale);
    drawNode(leaf2, 7.2, AppColors.accentMint, leafScale);
    drawNode(leaf3, 6.4, AppColors.accentSky, leafScale);
  }

  @override
  bool shouldRepaint(covariant _FamilyTreeEmblemPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
