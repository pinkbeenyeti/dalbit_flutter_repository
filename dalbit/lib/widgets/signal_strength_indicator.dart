import 'package:flutter/material.dart';

/// WiFi 신호 강도를 막대 형태로 표시하는 위젯
class SignalStrengthIndicator extends StatelessWidget {
  final int strength; // 0-4 범위의 강도
  final double barWidth;
  final double maxBarHeight;
  final Color activeColor;
  final Color inactiveColor;

  const SignalStrengthIndicator({
    super.key,
    required this.strength,
    this.barWidth = 4.0,
    this.maxBarHeight = 16.0,
    this.activeColor = Colors.green,
    this.inactiveColor = const Color(0xFFE0E0E0),
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(4, (index) {
        final barHeight = maxBarHeight * (0.3 + (index * 0.175)); // 점진적으로 높이 증가
        final isActive = index < strength;

        return Container(
          width: barWidth,
          height: barHeight,
          margin: const EdgeInsets.symmetric(horizontal: 0.5),
          decoration: BoxDecoration(
            color: isActive ? activeColor : inactiveColor,
            borderRadius: BorderRadius.circular(1),
          ),
        );
      }),
    );
  }
}
