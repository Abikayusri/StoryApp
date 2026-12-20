import 'package:material_ui/material_ui.dart';

class FadeSlideIn extends StatelessWidget {
  final Widget child;

  const FadeSlideIn({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeOut,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 32 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}
