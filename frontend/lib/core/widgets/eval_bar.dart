import 'package:flutter/material.dart';

class EvalBar extends StatelessWidget {
  final double eval; // + = white better, - = black better
  final double height;

  /// true = user is playing black side
  final bool isBlackSide;

  const EvalBar({
    super.key,
    required this.eval,
    this.height = 320,
    required this.isBlackSide,
  });

  @override
  Widget build(BuildContext context) {
    final double clamped = eval.clamp(-10.0, 10.0);

    // whitePortion = how much white advantage (0..1)
    final double whitePortion = ((clamped + 10) / 20).clamp(0.0, 1.0);
    final double blackPortion = 1 - whitePortion;

    // ✅ My side portion should be at bottom always
    // If I am white -> bottom = whitePortion
    // If I am black -> bottom = blackPortion
    final double myBottomPortion =
        isBlackSide ? blackPortion : whitePortion;

    final int topFlex = ((1 - myBottomPortion) * 1000).toInt().clamp(1, 999);
    final int bottomFlex = (myBottomPortion * 1000).toInt().clamp(1, 999);

    // ✅ Top color = Opponent
    final Color topColor = isBlackSide ? Colors.white : Colors.black;

    // ✅ Bottom color = Me
    final Color bottomColor = isBlackSide ? Colors.black : Colors.white;

    return Container(
      width: 22,
      height: height,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.grey.shade700),
        color: Colors.black.withOpacity(0.2),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Column(
          children: [
            Expanded(
              flex: topFlex,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  color: topColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(4)),
                ),
              ),
            ),
            Expanded(
              flex: bottomFlex,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                decoration: BoxDecoration(
                  color: bottomColor,
                  borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(4)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
