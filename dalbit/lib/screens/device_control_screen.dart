import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:provider/provider.dart';
import '../providers/bluetooth_provider.dart';
import '../widgets/widgets.dart';

class DeviceControlScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DeviceControlScreen({super.key, required this.device});

  @override
  State<DeviceControlScreen> createState() => _DeviceControlScreenState();
}

class _DeviceControlScreenState extends State<DeviceControlScreen> {
  bool _isDeviceConnected = false;
  String? _wifiStatus;

  @override
  void initState() {
    super.initState();
    _checkDeviceConnection();
  }

  Future<void> _checkDeviceConnection() async {
    setState(() {
      _isDeviceConnected = widget.device.isConnected;
    });
  }

  Future<void> _sendCommand(String command) async {
    try {
      final bluetoothProvider =
          Provider.of<BluetoothProvider>(context, listen: false);
      // 실제 명령 전송 로직 (BluetoothService에 메서드 추가 필요)
      // await bluetoothProvider.bluetoothService.sendCommand(widget.device, command);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('명령이 전송되었습니다: $command'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('명령 전송 실패: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('기기 제어'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _checkDeviceConnection,
            icon: const Icon(Icons.refresh),
            tooltip: '상태 새로고침',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 기기 정보 카드
            DeviceInfoCard(
              device: widget.device,
              isConnected: _isDeviceConnected,
              deviceType: 'DALBIT 기기',
              showConnectionStatus: true,
            ),

            const SizedBox(height: 24),

            // WiFi 상태 표시
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.wifi, color: Colors.green),
                        const SizedBox(width: 8),
                        Text(
                          'WiFi 연결 완료',
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ],
                    ),
                    if (_wifiStatus != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _wifiStatus!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 제어 버튼들
            Text(
              '기기 제어',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),

            const SizedBox(height: 16),

            // 제어 버튼 그리드
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildControlButton(
                    icon: Icons.power_settings_new,
                    label: '전원 ON/OFF',
                    color: Colors.red,
                    onTap: () => _sendCommand('POWER_TOGGLE'),
                  ),
                  _buildControlButton(
                    icon: Icons.brightness_6,
                    label: '밝기 조절',
                    color: Colors.orange,
                    onTap: () => _sendCommand('BRIGHTNESS_CONTROL'),
                  ),
                  _buildControlButton(
                    icon: Icons.thermostat,
                    label: '온도 설정',
                    color: Colors.blue,
                    onTap: () => _sendCommand('TEMPERATURE_CONTROL'),
                  ),
                  _buildControlButton(
                    icon: Icons.timer,
                    label: '타이머 설정',
                    color: Colors.purple,
                    onTap: () => _sendCommand('TIMER_SETTING'),
                  ),
                  _buildControlButton(
                    icon: Icons.settings,
                    label: '기기 설정',
                    color: Colors.grey,
                    onTap: () => _sendCommand('DEVICE_SETTINGS'),
                  ),
                  _buildControlButton(
                    icon: Icons.info,
                    label: '상태 조회',
                    color: Colors.teal,
                    onTap: () => _sendCommand('STATUS_CHECK'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 2,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
