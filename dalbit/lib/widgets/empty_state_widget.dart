import 'package:flutter/material.dart';

/// 빈 상태를 표시하는 위젯
class EmptyStateWidget extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? description;
  final Widget? action;

  const EmptyStateWidget({
    super.key,
    required this.icon,
    required this.title,
    this.description,
    this.action,
  });

  /// BLE 스캔 빈 상태용 팩토리 생성자
  factory EmptyStateWidget.bleScan() {
    return const EmptyStateWidget(
      icon: Icons.devices_other,
      title: 'DALBIT 기기를 찾기 위해\n스캔을 시작하세요',
      description: '기기가 전원이 켜져 있고 가까이 있는지 확인하세요',
    );
  }

  /// WiFi 네트워크 빈 상태용 팩토리 생성자
  factory EmptyStateWidget.wifiScan() {
    return const EmptyStateWidget(
      icon: Icons.wifi_off,
      title: 'WiFi 네트워크를 찾을 수 없습니다',
      description: '스캔을 다시 시도하거나 수동으로 추가해보세요',
    );
  }

  /// 블루투스 비활성화 상태용 팩토리 생성자
  factory EmptyStateWidget.bluetoothOff({VoidCallback? onTurnOn}) {
    return EmptyStateWidget(
      icon: Icons.bluetooth_disabled,
      title: '블루투스가 비활성화되어 있습니다',
      description: '설정에서 블루투스를 활성화해주세요',
      action: onTurnOn != null
          ? ElevatedButton(
              onPressed: onTurnOn,
              child: const Text('블루투스 활성화'),
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 64,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
            ),
            if (description != null) ...[
              const SizedBox(height: 8),
              Text(
                description!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
