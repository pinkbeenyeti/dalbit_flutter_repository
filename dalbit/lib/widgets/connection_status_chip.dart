import 'package:flutter/material.dart';

/// 연결 상태를 표시하는 칩 위젯
class ConnectionStatusChip extends StatelessWidget {
  final bool isConnected;
  final String? customText;
  final double? fontSize;

  const ConnectionStatusChip({
    super.key,
    required this.isConnected,
    this.customText,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final text = customText ?? (isConnected ? '연결됨' : '연결되지 않음');
    final color = isConnected ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: fontSize ?? 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
