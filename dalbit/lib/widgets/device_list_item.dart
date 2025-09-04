import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// BLE 스캔 결과에서 사용하는 기기 목록 아이템 위젯
class DeviceListItem extends StatelessWidget {
  final BluetoothDevice device;
  final VoidCallback? onTap;
  final Widget? trailing;
  final String? subtitle;

  const DeviceListItem({
    super.key,
    required this.device,
    this.onTap,
    this.trailing,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final deviceName =
        device.platformName.isEmpty ? '알 수 없는 기기' : device.platformName;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: Colors.blue.shade100,
          child: Icon(
            Icons.devices_other,
            color: Colors.blue.shade700,
          ),
        ),
        title: Text(
          deviceName,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'MAC: ${device.remoteId}',
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle ?? '연결 가능',
              style: const TextStyle(
                color: Colors.green,
                fontSize: 12,
              ),
            ),
          ],
        ),
        trailing: trailing ??
            const Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey,
              size: 16,
            ),
        onTap: onTap,
      ),
    );
  }
}
