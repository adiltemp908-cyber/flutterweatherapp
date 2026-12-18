import 'dart:math' as math;

import 'package:flutter/material.dart';








class SoftStretch extends StatefulWidget {
  const SoftStretch({super.key, required this.child, this.maxStretch = 0.035});

  final Widget child;

  
  
  final double maxStretch;

  @override
  State<SoftStretch> createState() => _SoftStretchState();
}

class _SoftStretchState extends State<SoftStretch>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  
  double _stretch = 0;
  double _from = 0;
  double _pull = 0;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 380),
        )..addListener(() {
          setState(() {
            _stretch =
                _from * (1 - Curves.easeOutCubic.transform(_controller.value));
          });
        });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  
  void _release([double? from]) {
    final start = from ?? _stretch;
    if (start == 0) return;
    _from = start;
    _controller.forward(from: 0);
  }

  bool _onScroll(ScrollNotification n) {
    
    if (n.depth != 0 || n.metrics.axis != Axis.vertical) return false;

    if (n is ScrollStartNotification) {
      _pull = 0;
    } else if (n is OverscrollNotification) {
      if (n.dragDetails != null) {
        
        _controller.stop();
        _pull += n.overscroll;
        final amount = (_pull / n.metrics.viewportDimension).clamp(-1.0, 1.0);
        setState(() {
          
          _stretch =
              amount.sign *
              widget.maxStretch *
              (1 - math.exp(-3 * amount.abs()));
        });
      } else if (n.velocity != 0) {
        
        final strength =
            (n.velocity.abs() / 6000).clamp(0.0, 1.0) * widget.maxStretch * 0.6;
        _release(n.velocity.sign * strength);
      }
    } else if (n is ScrollUpdateNotification) {
      
      if (_pull != 0) {
        _pull = 0;
        _release();
      }
    } else if (n is ScrollEndNotification) {
      _pull = 0;
      if (!_controller.isAnimating) _release();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    
    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: ClipRect(
        child: Transform(
          alignment: _stretch < 0
              ? Alignment.topCenter
              : Alignment.bottomCenter,
          transform: Matrix4.diagonal3Values(1, 1 + _stretch.abs(), 1),
          child: widget.child,
        ),
      ),
    );
  }
}
