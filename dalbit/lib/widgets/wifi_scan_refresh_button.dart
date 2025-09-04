import 'package:flutter/material.dart';

/// WiFi 네트워크 목록 새로고침 버튼 위젯
class WiFiScanRefreshButton extends StatelessWidget {
  final bool isScanning;
  final VoidCallback? onRefresh;

  const WiFiScanRefreshButton({
    super.key,
    required this.isScanning,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: isScanning
          ? const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.refresh),
      onPressed: isScanning ? null : onRefresh,
      tooltip: '새로고침',
    );
  }
}
