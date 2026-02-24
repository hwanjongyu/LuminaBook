import 'package:flutter/material.dart';

class StaggeredFadeInItem extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration delayStep;

  const StaggeredFadeInItem({
    super.key,
    required this.index,
    required this.child,
    this.delayStep = const Duration(milliseconds: 50),
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      // 인덱스에 따른 지연 효과 계산
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}
