// widgets/arrow_transition_widget.dart
//
// Wraps Arrow3DWidget with a smooth fade+scale transition whenever
// the direction changes, so the 3D model doesn't snap abruptly.

import 'package:flutter/material.dart';
import 'arrow_3d_widget.dart';

class ArrowTransitionWidget extends StatefulWidget {
  final String direction;
  final bool nearDestination;
  final double remainingDistance;

  const ArrowTransitionWidget({
    super.key,
    required this.direction,
    required this.remainingDistance,
    this.nearDestination = false,
  });

  @override
  State<ArrowTransitionWidget> createState() => _ArrowTransitionWidgetState();
}

class _ArrowTransitionWidgetState extends State<ArrowTransitionWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _opacity;
  late Animation<double> _scale;

  String _displayedDirection = 'forward';

  @override
  void initState() {
    super.initState();
    _displayedDirection = widget.direction;

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _opacity = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _scale = Tween<double>(begin: 0.75, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeOutBack));

    _ctrl.forward();
  }

  @override
  void didUpdateWidget(ArrowTransitionWidget old) {
    super.didUpdateWidget(old);
    if (old.direction != widget.direction) {
      // Fade out → swap direction → fade in
      _ctrl.reverse().then((_) {
        if (mounted) {
          setState(() => _displayedDirection = widget.direction);
          _ctrl.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.scale(
          scale: _scale.value,
          child: child,
        ),
      ),
      child: Arrow3DWidget(
        direction: _displayedDirection,
        nearDestination: widget.nearDestination,
      ),
    );
  }
}
