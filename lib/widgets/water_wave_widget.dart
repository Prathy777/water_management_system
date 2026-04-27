/// ============================================================
/// File: lib/widgets/water_wave_widget.dart
/// Description: A custom animated widget that simulates a water
///              wave filling a circular container. The fill level
///              corresponds to the tank's water percentage.
/// ============================================================

import 'dart:math';
import 'package:flutter/material.dart';

class WaterWaveWidget extends StatefulWidget {
  /// Water level from 0.0 to 100.0
  final double waterLevel;

  /// Size (diameter) of the circular container
  final double size;

  const WaterWaveWidget({
    super.key,
    required this.waterLevel,
    this.size = 240.0,
  });

  @override
  State<WaterWaveWidget> createState() => _WaterWaveWidgetState();
}

class _WaterWaveWidgetState extends State<WaterWaveWidget>
    with TickerProviderStateMixin {
  late AnimationController _waveController;
  late AnimationController _levelController;
  late Animation<double> _levelAnimation;
  double _previousLevel = 0.0;

  @override
  void initState() {
    super.initState();

    // Wave animation: loops forever to create ripple effect
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();

    // Level animation: smoothly transitions between water levels
    _previousLevel = widget.waterLevel;
    _levelController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _levelAnimation = Tween<double>(
      begin: _previousLevel,
      end: _previousLevel,
    ).animate(CurvedAnimation(
      parent: _levelController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void didUpdateWidget(covariant WaterWaveWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.waterLevel != widget.waterLevel) {
      _levelAnimation = Tween<double>(
        begin: _previousLevel,
        end: widget.waterLevel,
      ).animate(CurvedAnimation(
        parent: _levelController,
        curve: Curves.easeInOut,
      ));
      _levelController.forward(from: 0.0);
      _previousLevel = widget.waterLevel;
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    _levelController.dispose();
    super.dispose();
  }

  /// Determine the water color based on the current level
  Color _getWaterColor(double level) {
    if (level < 20) return const Color(0xFFE53935); // Red – critical
    if (level < 40) return const Color(0xFFFF9800); // Orange – low
    if (level < 60) return const Color(0xFF29B6F6); // Light blue – medium
    return const Color(0xFF0277BD); // Ocean blue – good
  }

  Color _getWaterColorLight(double level) {
    if (level < 20) return const Color(0xFFEF9A9A);
    if (level < 40) return const Color(0xFFFFCC80);
    if (level < 60) return const Color(0xFF81D4FA);
    return const Color(0xFF4FC3F7);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_waveController, _levelController]),
      builder: (context, child) {
        final currentLevel = _levelAnimation.value;
        return SizedBox(
          width: widget.size,
          height: widget.size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer ring / background circle
              Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.grey.shade100,
                  border: Border.all(
                    color: _getWaterColor(currentLevel).withOpacity(0.3),
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _getWaterColor(currentLevel).withOpacity(0.2),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
              ),

              // Wave clipper
              ClipOval(
                child: SizedBox(
                  width: widget.size - 8,
                  height: widget.size - 8,
                  child: CustomPaint(
                    painter: _WavePainter(
                      wavePhase: _waveController.value,
                      waterLevel: currentLevel / 100.0,
                      color: _getWaterColor(currentLevel),
                      lightColor: _getWaterColorLight(currentLevel),
                    ),
                    size: Size(widget.size - 8, widget.size - 8),
                  ),
                ),
              ),

              // Percentage text overlay
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${currentLevel.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: widget.size * 0.16,
                      fontWeight: FontWeight.w800,
                      color: currentLevel > 55
                          ? Colors.white
                          : _getWaterColor(currentLevel),
                      shadows: currentLevel > 55
                          ? [
                              Shadow(
                                color: Colors.black.withOpacity(0.3),
                                blurRadius: 4,
                              )
                            ]
                          : null,
                    ),
                  ),
                  Text(
                    'Water Level',
                    style: TextStyle(
                      fontSize: widget.size * 0.06,
                      fontWeight: FontWeight.w500,
                      color: currentLevel > 55
                          ? Colors.white.withOpacity(0.9)
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Custom painter that draws two layered sine waves
/// to simulate a realistic water surface
class _WavePainter extends CustomPainter {
  final double wavePhase;
  final double waterLevel; // 0.0 to 1.0
  final Color color;
  final Color lightColor;

  _WavePainter({
    required this.wavePhase,
    required this.waterLevel,
    required this.color,
    required this.lightColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // The Y position where water starts (top of water)
    final waterTop = h * (1.0 - waterLevel);

    // ── Background wave (lighter, slightly offset) ──
    final bgPath = Path();
    bgPath.moveTo(0, h);
    for (double x = 0; x <= w; x++) {
      final y = waterTop +
          sin((x / w * 2 * pi) + (wavePhase * 2 * pi) + 1.0) * 6 +
          cos((x / w * 3 * pi) + (wavePhase * 2 * pi)) * 3;
      if (x == 0) {
        bgPath.lineTo(0, y);
      } else {
        bgPath.lineTo(x, y);
      }
    }
    bgPath.lineTo(w, h);
    bgPath.close();

    canvas.drawPath(
      bgPath,
      Paint()..color = lightColor.withOpacity(0.5),
    );

    // ── Foreground wave (primary color) ──
    final fgPath = Path();
    fgPath.moveTo(0, h);
    for (double x = 0; x <= w; x++) {
      final y = waterTop +
          sin((x / w * 2 * pi) + (wavePhase * 2 * pi)) * 5 +
          cos((x / w * 4 * pi) + (wavePhase * 2 * pi) + 0.5) * 2;
      if (x == 0) {
        fgPath.lineTo(0, y);
      } else {
        fgPath.lineTo(x, y);
      }
    }
    fgPath.lineTo(w, h);
    fgPath.close();

    canvas.drawPath(
      fgPath,
      Paint()..color = color.withOpacity(0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.wavePhase != wavePhase ||
      oldDelegate.waterLevel != waterLevel ||
      oldDelegate.color != color;
}
