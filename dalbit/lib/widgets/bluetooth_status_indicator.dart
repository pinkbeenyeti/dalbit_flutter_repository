import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'bluetooth_state_helper.dart';

/// 블루투스 상태를 표시하는 위젯
class BluetoothStatusIndicator extends StatelessWidget {
  final BluetoothAdapterState state;
  final bool isScanning;
  final int deviceCount;

  const BluetoothStatusIndicator({
    super.key,
    required this.state,
    this.isScanning = false,
    this.deviceCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  isScanning ? Icons.search : Icons.bluetooth_searching,
                  color: isScanning ? Colors.blue : Colors.grey,
                ),
                const SizedBox(width: 8),
                Text(
                  isScanning ? '스캔 중...' : '대기 중',
                  style: const TextStyle(fontSize: 16),
                ),
                const Spacer(),
                Text(
                  '발견된 기기: ${deviceCount}개',
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  BluetoothStateHelper.getAdapterStateIcon(state),
                  color: BluetoothStateHelper.getAdapterStateColor(state),
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  BluetoothStateHelper.getAdapterStateText(state),
                  style: TextStyle(
                    color: BluetoothStateHelper.getAdapterStateColor(state),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
