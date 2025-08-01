import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

class MultiTouchGestureDetector extends StatefulWidget {
  final Widget child;
  final Function(double dx, double dy) onMouseMove;
  final VoidCallback onLeftClick;
  final VoidCallback onRightClick;
  final Function(double delta) onScroll;
  final Function(double scale) onZoom;
  final bool enableMultiTouch;

  const MultiTouchGestureDetector({
    super.key,
    required this.child,
    required this.onMouseMove,
    required this.onLeftClick,
    required this.onRightClick,
    required this.onScroll,
    required this.onZoom,
    this.enableMultiTouch = true,
  });

  @override
  State<MultiTouchGestureDetector> createState() =>
      _MultiTouchGestureDetectorState();
}

class _MultiTouchGestureDetectorState extends State<MultiTouchGestureDetector> {
  final Map<int, Offset> _activeTouches = {};

  double _scrollAccumulator = 0.0;
  double _initialDistance = 0.0;
  bool _isMultiTouchGesture = false;

  static const double _scrollThreshold = 8.0;
  static const double _tapThreshold = 15.0;

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: _handlePointerDown,
      onPointerMove: _handlePointerMove,
      onPointerUp: _handlePointerUp,
      onPointerCancel: _handlePointerCancel,
      child: widget.child,
    );
  }

  void _handlePointerDown(PointerDownEvent event) {
    _activeTouches[event.pointer] = event.localPosition;

    if (_activeTouches.length == 2 && widget.enableMultiTouch) {
      _initializeMultiTouchGesture();
    }
  }

  void _handlePointerMove(PointerMoveEvent event) {
    if (!_activeTouches.containsKey(event.pointer)) return;

    _activeTouches[event.pointer] = event.localPosition;

    if (_activeTouches.length == 1 && !_isMultiTouchGesture) {
      _handleSingleTouchMove(event);
    } else if (_activeTouches.length == 2 && widget.enableMultiTouch) {
      _handleMultiTouchMove(event);
    }
  }

  void _handlePointerUp(PointerUpEvent event) {
    if (!_activeTouches.containsKey(event.pointer)) return;

    final touchPosition = _activeTouches[event.pointer]!;
    _activeTouches.remove(event.pointer);

    if (_activeTouches.isEmpty) {
      _handleTap(touchPosition, event.localPosition);
      _isMultiTouchGesture = false;
      _scrollAccumulator = 0.0;
    }

    if (_activeTouches.length == 1) {
      _isMultiTouchGesture = false;
      _scrollAccumulator = 0.0;
    }
  }

  void _handlePointerCancel(PointerCancelEvent event) {
    _activeTouches.remove(event.pointer);
    if (_activeTouches.isEmpty) {
      _isMultiTouchGesture = false;
    }
  }

  void _initializeMultiTouchGesture() {
    if (_activeTouches.length == 2) {
      final touches = _activeTouches.values.toList();
      _initialDistance = _calculateDistance(touches[0], touches[1]);
      _isMultiTouchGesture = true;
    }
  }

  void _handleSingleTouchMove(PointerMoveEvent event) {
    if (_isMultiTouchGesture) return;

    final delta = event.delta; // 👉 RAW, no scaling here
    widget.onMouseMove(delta.dx, delta.dy);
  }

  void _handleMultiTouchMove(PointerMoveEvent event) {
    if (!_isMultiTouchGesture || _activeTouches.length != 2) return;

    final touches = _activeTouches.values.toList();
    final currentDistance = _calculateDistance(touches[0], touches[1]);

    // Scroll
    final scrollDelta = event.delta.dy;
    _scrollAccumulator += scrollDelta;

    if (_scrollAccumulator.abs() >= _scrollThreshold) {
      final scrollAmount = (_scrollAccumulator / _scrollThreshold).round() * 3;
      widget.onScroll(-scrollAmount.toDouble());
      _scrollAccumulator = 0.0;
    }

    // Zoom
    final scaleChange = currentDistance / _initialDistance;
    if ((scaleChange - 1.0).abs() > 0.1) {
      widget.onZoom(scaleChange);
      _initialDistance = currentDistance;
    }
  }

  void _handleTap(Offset startPosition, Offset endPosition) {
    final distance = _calculateDistance(startPosition, endPosition);

    if (distance < _tapThreshold) {
      widget.onLeftClick();
    }
  }

  double _calculateDistance(Offset p1, Offset p2) => (p1 - p2).distance;
}
