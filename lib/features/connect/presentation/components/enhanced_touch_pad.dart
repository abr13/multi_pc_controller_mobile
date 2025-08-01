import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../settings/data/model/settings_model.dart';
import '../../bloc/connect_bloc.dart';
import '../../bloc/connect_event.dart';
import 'multi_touch_gesture_detector.dart';

class EnhancedTouchPad extends StatefulWidget {
  final Function(double dx, double dy) onMouseMove;
  final Function(double delta) onScroll;
  final Function(double scale) onZoom;
  final MouseSettings mouseSettings;
  final FeedbackSettings feedbackSettings;

  const EnhancedTouchPad({
    super.key,
    required this.onMouseMove,
    required this.onScroll,
    required this.onZoom,
    required this.mouseSettings,
    required this.feedbackSettings,
  });

  @override
  State<EnhancedTouchPad> createState() => _EnhancedTouchPadState();
}

class _EnhancedTouchPadState extends State<EnhancedTouchPad>
    with TickerProviderStateMixin {
  Offset _cursorPosition = const Offset(150, 100);
  late AnimationController _cursorAnimationController;

  @override
  void initState() {
    super.initState();
    _cursorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
      lowerBound: 0.8,
      upperBound: 1.2,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _cursorAnimationController.dispose();
    super.dispose();
  }

  void _sendLeftClick() {
    context.read<ConnectBloc>().add(SendLeftClickEvent());
    if (widget.feedbackSettings.hapticFeedback) {
      HapticFeedback.lightImpact();
    }
    if (widget.mouseSettings.animations) {
      _cursorAnimationController.forward().then((_) {
        _cursorAnimationController.reverse();
      });
    }
  }

  void _sendRightClick() {
    context.read<ConnectBloc>().add(SendRightClickEvent());
    if (widget.feedbackSettings.hapticFeedback) {
      HapticFeedback.lightImpact();
    }
    if (widget.mouseSettings.animations) {
      _cursorAnimationController.forward().then((_) {
        _cursorAnimationController.reverse();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Container(
        width: double.infinity,
        height: 400,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade300, width: 2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Expanded(
              child: Stack(
                children: [
                  MultiTouchGestureDetector(
                    onMouseMove: (dx, dy) {
                      // ✅ Send scaled to server
                      final adjustedDx = dx * widget.mouseSettings.sensitivity;
                      final adjustedDy = dy * widget.mouseSettings.sensitivity;
                      widget.onMouseMove(adjustedDx, adjustedDy);

                      // ✅ Local cursor RAW
                      setState(() {
                        final newPos = _cursorPosition + Offset(dx, dy);

                        const pad = 16.0; // your Container padding
                        const cursorRadius = 0.0;

                        _cursorPosition = Offset(
                          newPos.dx.clamp(
                            pad + cursorRadius,
                            350 - pad - cursorRadius,
                          ),
                          newPos.dy.clamp(
                            pad + cursorRadius,
                            300 - pad - cursorRadius,
                          ),
                        );
                      });
                    },

                    onLeftClick: _sendLeftClick,
                    onRightClick: _sendRightClick,
                    onScroll: widget.onScroll,
                    onZoom: widget.onZoom,
                    enableMultiTouch: widget.mouseSettings.multiTouch,
                    child: Container(
                      width: double.infinity,
                      height: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        gradient: LinearGradient(
                          colors: [Colors.grey.shade100, Colors.grey.shade200],
                        ),
                      ),
                    ),
                  ),

                  // Optional grid
                  if (widget.mouseSettings.showGrid)
                    IgnorePointer(
                      child: CustomPaint(
                        painter: _TouchPadGridPainter(),
                        size: Size.infinite,
                      ),
                    ),

                  // Visual cursor (with or without animation)
                  widget.mouseSettings.animations
                      ? AnimatedBuilder(
                          animation: _cursorAnimationController,
                          builder: (context, child) {
                            return _buildCursor(
                              scale: _cursorAnimationController.value,
                            );
                          },
                        )
                      : _buildCursor(scale: 1.0),
                ],
              ),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildClickButton(
                  label: 'Left Click',
                  icon: Icons.mouse,
                  onTap: _sendLeftClick,
                ),
                _buildClickButton(
                  label: 'Right Click',
                  icon: Icons.mouse_outlined,
                  onTap: _sendRightClick,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCursor({required double scale}) {
    return Positioned(
      left: _cursorPosition.dx - 10,
      top: _cursorPosition.dy - 10,
      child: IgnorePointer(
        child: Transform.scale(
          scale: scale,
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.7),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.blue.shade800, width: 2),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildClickButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.blue.shade700),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TouchPadGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.grey.withOpacity(0.2)
      ..strokeWidth = 0.5;

    for (double x = 0; x <= size.width; x += 30) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
