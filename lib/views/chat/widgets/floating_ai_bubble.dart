import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class FloatingAiBubble extends StatefulWidget {
  const FloatingAiBubble({super.key});

  @override
  State<FloatingAiBubble> createState() => _FloatingAiBubbleState();
}

class _FloatingAiBubbleState extends State<FloatingAiBubble>
    with SingleTickerProviderStateMixin {
  static const double _size = 54;
  static const double _edgePadding = 14;

  Offset? _position;
  bool _isDragging = false;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final topSafe = MediaQuery.of(context).padding.top + 12;

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight;
        final minX = _edgePadding;
        final maxX = (maxW - _size - _edgePadding).clamp(minX, double.infinity);
        final minY = topSafe;
        final maxY = (maxH - _size - _edgePadding).clamp(minY, double.infinity);

        final defaultPos = Offset(
          maxX,
          (maxH - _size - 90).clamp(minY, maxY),
        );

        final current = _position == null
            ? defaultPos
            : Offset(
                _position!.dx.clamp(minX, maxX),
                _position!.dy.clamp(minY, maxY),
              );

        return Stack(
          children: [
            AnimatedPositioned(
              duration: _isDragging
                  ? Duration.zero
                  : const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              left: current.dx,
              top: current.dy,
              child: GestureDetector(
                onTap: () => context.push('/home/chat'),
                onPanStart: (_) {
                  setState(() {
                    _isDragging = true;
                    _position = current;
                  });
                },
                onPanUpdate: (details) {
                  setState(() {
                    final next = (_position ?? current) + details.delta;
                    _position = Offset(
                      next.dx.clamp(minX, maxX),
                      next.dy.clamp(minY, maxY),
                    );
                  });
                },
                onPanEnd: (_) {
                  setState(() {
                    _isDragging = false;
                    final pos = _position ?? current;
                    final snapX = (pos.dx + _size / 2) < maxW / 2 ? minX : maxX;
                    _position = Offset(snapX, pos.dy.clamp(minY, maxY));
                  });
                },
                child: AnimatedScale(
                  scale: _isDragging ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 140),
                  child: Tooltip(
                    message: 'AI hỏi đáp sức khỏe',
                    child: AnimatedBuilder(
                      animation: _pulseAnim,
                      builder: (context, child) {
                        final glowOpacity = 0.24 + (_pulseAnim.value * 0.16);
                        final glowBlur = 14.0 + (_pulseAnim.value * 6.0);
                        return Container(
                          width: _size,
                          height: _size,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(19),
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF047857),
                                Color(0xFF059669),
                                Color(0xFF0EA5E9),
                              ],
                              stops: [0.0, 0.55, 1.0],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.42),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF059669)
                                    .withValues(alpha: glowOpacity),
                                blurRadius: glowBlur,
                                spreadRadius: 1,
                                offset: const Offset(0, 6),
                              ),
                              BoxShadow(
                                color: const Color(0xFF0F172A)
                                    .withValues(alpha: 0.12),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Positioned(
                              top: -14,
                              left: -14,
                              child: Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: RadialGradient(
                                    colors: [
                                      Colors.white.withValues(alpha: 0.32),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.auto_awesome_rounded,
                                  color: Colors.white,
                                  size: 22,
                                ),
                                SizedBox(height: 1),
                                Text(
                                  'AI',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                    height: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
