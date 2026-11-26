import 'package:flutter/material.dart';

class AppAnimations {
  AppAnimations._();

  // Durações
  static const Duration durationInstant = Duration.zero;
  static const Duration durationFast = Duration(milliseconds: 150);
  static const Duration durationNormal = Duration(milliseconds: 300);
  static const Duration durationSlow = Duration(milliseconds: 500);
  static const Duration durationVerySlow = Duration(milliseconds: 800);

  // Curvas
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeOut = Curves.easeOut;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve linear = Curves.linear;
  static const Curve bounceOut = Curves.bounceOut;
  static const Curve elasticOut = Curves.elasticOut;
  static const Curve fastOutSlowIn = Curves.fastOutSlowIn;
  static const Curve decelerate = Curves.decelerate;

  // Curvas customizadas para o Gestor Cezinha
  static const Curve easeInOutCubic = Cubic(0.645, 0.045, 0.355, 1.0);
  static const Curve easeOutExpo = Cubic(0.19, 1.0, 0.22, 1.0);
  static const Curve easeInBack = Cubic(0.6, -0.28, 0.735, 0.045);
  static const Curve easeOutBack = Cubic(0.175, 0.885, 0.32, 1.275);

  // Transições de página
  static const PageTransitionsTheme pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: CupertinoPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: CupertinoPageTransitionsBuilder(),
    },
  );

  // Predefinições de animação
  static Animation<double> fadeIn(
    AnimationController controller, {
    double delay = 0.0,
    Curve curve = Curves.easeIn,
  }) {
    return CurvedAnimation(
      parent: controller,
      curve: Interval(delay, delay + 0.3, curve: curve),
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
        curve: Interval(delay, delay + 0.3, curve: curve),
      ),
    );
  }

  static Animation<Offset> slideDown(
    AnimationController controller, {
    double delay = 0.0,
    double offset = -0.05,
    Curve curve = Curves.easeOut,
  }) {
    return Tween<Offset>(begin: Offset(0, offset), end: Offset.zero).animate(
      CurvedAnimation(
        parent: controller,
        curve: Interval(delay, delay + 0.3, curve: curve),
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
        curve: Interval(delay, delay + 0.3, curve: curve),
      ),
    );
  }

  // Widgets animados prontos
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

  // Padrão de staggered animation para listas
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
