import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../features/kaleidoscope/kaleidoscope_page.dart';
import 'painters/restart_nebula.dart';
import 'painters/sparkle.dart';
import 'widgets/logo_naked.dart';

class IntroSplashPage extends StatefulWidget {
  const IntroSplashPage({super.key});

  @override
  State<IntroSplashPage> createState() => _IntroSplashPageState();
}

class _IntroSplashPageState extends State<IntroSplashPage>
    with TickerProviderStateMixin {
  late final AnimationController _fxCtrl;
  late final AnimationController _logoCtrl;
  late final AnimationController _progressCtrl;
  Timer? _endTimer;

  @override
  void initState() {
    super.initState();

    _fxCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();
    _logoCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();
    _progressCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..forward();

    _endTimer = Timer(const Duration(seconds: 4), () {
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (_, __, ___) => const KaleidoscopePage(),
          transitionsBuilder: (_, animation, __, child) {
            return FadeTransition(opacity: animation, child: child);
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _endTimer?.cancel();
    _fxCtrl.dispose();
    _logoCtrl.dispose();
    _progressCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _fxCtrl,
              builder: (context, _) {
                final t = _fxCtrl.value.clamp(0.0, 1.0);
                final fade = Curves.easeInOut.transform(
                  t < 0.10 ? t / 0.10 : (t > 0.94 ? (1 - t) / 0.06 : 1.0),
                );

                return Opacity(
                  opacity: fade.clamp(0.0, 1.0),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                          child: ColoredBox(color: Colors.white)),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: RestartNebulaPainter(progress: t),
                        ),
                      ),
                      Positioned.fill(
                        child: CustomPaint(
                          painter: SparklePainter(progress: t),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Center(
            child: AnimatedBuilder(
              animation: Listenable.merge([_logoCtrl, _progressCtrl]),
              builder: (_, __) {
                final t = Curves.easeInOutCubic.transform(_logoCtrl.value);
                final p = _progressCtrl.value.clamp(0.0, 1.0);

                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Transform.rotate(
                        angle: -6 * math.pi * t,
                        child: const LogoNaked(
                          assetPath: 'assets/logo.png',
                          size: 180,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        '頂極制作所',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.2,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '療愈萬花筒',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.0,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _CrystalProgressBar(value: p),
                      const SizedBox(height: 10),
                      Text(
                        '${(p * 100).floor()}%',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CrystalProgressBar extends StatelessWidget {
  const _CrystalProgressBar({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        width: 280,
        height: 14,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0x55FF2D55),
              Color(0x40E91E63),
              Color(0x30FF8A80),
            ],
          ),
          border: Border.all(color: const Color(0x55FFFFFF)),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: ColoredBox(color: Colors.black.withOpacity(0.08)),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: v,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xA0FF2D55),
                        Color(0x90FF5C8A),
                        Color(0x70FFD1D9),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
