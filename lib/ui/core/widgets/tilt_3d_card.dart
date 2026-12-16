import 'package:flutter/material.dart';

/// Interactive 3D perspective wrapper responding to pointer hover on desktop/trackpad
/// while gracefully respecting system reduced-motion settings.
class Tilt3DCard extends StatefulWidget {
  /// Creates a [Tilt3DCard].
  const Tilt3DCard({
    super.key,
    required this.child,
    this.maxTiltRadians = 0.06,
    this.hoverScale = 1.015,
    this.borderRadius = 16,
  });

  final Widget child;
  final double maxTiltRadians;
  final double hoverScale;
  final double borderRadius;

  @override
  State<Tilt3DCard> createState() => _Tilt3DCardState();
}

class _Tilt3DCardState extends State<Tilt3DCard> {
  double _normX = 0;
  double _normY = 0;
  bool _hovered = false;

  void _updatePointer(PointerEvent details) {
    final renderObj = context.findRenderObject();
    if (renderObj is! RenderBox || !renderObj.hasSize) return;
    final w = renderObj.size.width;
    final h = renderObj.size.height;
    if (w <= 0 || h <= 0) return;

    final dx = ((details.localPosition.dx / w) - 0.5) * 2.0;
    final dy = ((details.localPosition.dy / h) - 0.5) * 2.0;
    setState(() {
      _hovered = true;
      _normX = dx.clamp(-1.0, 1.0);
      _normY = dy.clamp(-1.0, 1.0);
    });
  }

  void _resetPointer() {
    if (!_hovered && _normX == 0 && _normY == 0) return;
    setState(() {
      _hovered = false;
      _normX = 0;
      _normY = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return widget.child;
    }

    final rotateY = _normX * widget.maxTiltRadians;
    final rotateX = -_normY * widget.maxTiltRadians;
    final scale = _hovered ? widget.hoverScale : 1.0;

    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.0012)
      ..rotateX(rotateX)
      ..rotateY(rotateY);

    return MouseRegion(
      onEnter: _updatePointer,
      onHover: _updatePointer,
      onExit: (_) => _resetPointer(),
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          transform: transform,
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: const Color(0xFF241E1C).withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: Offset(-_normX * 8, 12 - _normY * 6),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: const Color(0xFF241E1C).withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
