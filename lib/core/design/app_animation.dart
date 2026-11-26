import 'package:flutter/material.dart';

class AppAnimation {
  AppAnimation._();

  static const Duration instant = Duration.zero;
  static const Duration fast = Duration(milliseconds: 120);
  static const Duration normal = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration verySlow = Duration(milliseconds: 500);

  static const Duration hover = Duration(milliseconds: 120);
  static const Duration click = Duration(milliseconds: 180);
  static const Duration screenChange = Duration(milliseconds: 250);
  static const Duration bottomSheet = Duration(milliseconds: 300);
  static const Duration dialog = Duration(milliseconds: 220);

  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve linear = Curves.linear;
  static const Curve bounceOut = Curves.bounceOut;
  static const Curve elasticOut = Curves.elasticOut;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve decelerate = Curves.decelerate;

  static const Curve easeOutCubic = Cubic(0.215, 0.61, 0.355, 1.0);
  static const Curve easeOutQuart = Cubic(0.165, 0.84, 0.44, 1.0);
  static const Curve easeInOutCubic = Cubic(0.645, 0.045, 0.355, 1.0);
  static const Curve easeOutExpo = Cubic(0.19, 1.0, 0.22, 1.0);
  static const Curve easeInBack = Cubic(0.6, -0.28, 0.735, 0.045);
  static const Curve easeOutBack = Cubic(0.175, 0.885, 0.32, 1.275);

  static const PageTransitionsTheme pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
    },
  );

  static Animation<double> fadeIn(
    AnimationController controller, {
    double delay = 0.0,
    Curve curve = Curves.easeIn,
  }) {
    return CurvedAnimation(
      parent: controller,
      curve: Interval(delay, (delay + 0.3).clamp(0.0, 1.0), curve: curve),
    );
  }

  static Animation<Offset> slideUp(
    AnimationController controller, {
    double delay = 0.0,
    double offset = 0.05,
    Curve curve = Curves.easeOut,
  }) {
    return Tween<Offset>(begin: Offset(0, offset), end: Offset.zero).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(delay, (delay + 0.3).clamp(0.0, 1.0), curve: curve),
      ),
    );
  }

  static Animation<double> scale(
    AnimationController controller, {
    double delay = 0.0,
    double begin = 0.9,
    Curve curve = Curves.easeOutBack,
  }) {
    return Tween<double>(begin: begin, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(delay, (delay + 0.3).clamp(0.0, 1.0), curve: curve),
      ),
    );
  }

  static Widget fadeTransition(
    AnimationController controller, {
    required Widget child,
    double delay = 0.0,
  }) {
    return FadeTransition(
      opacity: fadeIn(controller, delay: delay),
      child: child,
    );
  }

  static Widget fadeSlideTransition(
    AnimationController controller, {
    required Widget child,
    double delay = 0.0,
    double slideOffset = 0.05,
  }) {
    return FadeTransition(
      opacity: fadeIn(controller, delay: delay),
      child: SlideTransition(
        position: slideUp(controller, delay: delay, offset: slideOffset),
        child: child,
      ),
    );
  }

  static List<Widget> staggeredList<T>({
    required List<T> items,
    required Widget Function(T item, int index, double delay) builder,
    double baseDelay = 0.0,
    double staggerDelay = 0.05,
  }) {
    return items.asMap().entries.map((entry) {
      final delay = baseDelay + (entry.key * staggerDelay);
      return builder(entry.value, entry.key, delay);
    }).toList();
  }
}

extension AnimatedNum on num {
  Duration get ms => Duration(milliseconds: toInt());
}
