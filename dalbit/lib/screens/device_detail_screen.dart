import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import '../providers/bluetooth_provider.dart';
import '../widgets/widgets.dart';
import 'wifi_setup_screen.dart';

class DeviceDetailScreen extends StatefulWidget {
  final BluetoothDevice device;

  const DeviceDetailScreen({super.key, required this.device});

  @override
  State<DeviceDetailScreen> createState() => _DeviceDetailScreenState();
}

class _DeviceDetailScreenState extends State<DeviceDetailScreen> {
  bool _isConnecting = false;
  bool _isConnected = false;

  @override
  void initState() {
    super.initState();
    _checkConnectionStatus();
  }

  Future<void> _checkConnectionStatus() async {
    // 연결 상태 확인 로직
    Provider.of<BluetoothProvider>(context, listen: false);

    // 실제 연결 상태 체크
    setState(() {
      _isConnected = widget.device.isConnected;
    });
  }

  Future<void> _connectToDevice() async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final provider = Provider.of<BluetoothProvider>(context, listen: false);
      final success =
          await provider.bluetoothService.connectToDevice(widget.device);

      setState(() {
        _isConnecting = false;
        _isConnected = success;
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('디바이스에 연결되었습니다!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isConnecting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('연결 실패: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToWifiSetup() {
    if (!_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('WiFi 설정을 위해 먼저 디바이스에 연결해주세요'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WiFiSetupScreen(device: widget.device),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.device.platformName.isNotEmpty
            ? widget.device.platformName
            : '알 수 없는 기기'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 기기 정보 카드
            DeviceInfoCard(
              device: widget.device,
              isConnected: _isConnected,
              deviceType: 'DALBIT 기기',
              showConnectionStatus: true,
            ),

            const SizedBox(height: 24),

            // 연결 버튼
            if (!_isConnected)
              LoadingButton(
                onPressed: _connectToDevice,
                text: '디바이스 연결',
                isLoading: _isConnecting,
                icon: Icons.bluetooth_connected,
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),

            const SizedBox(height: 16),

            // WiFi 설정 버튼
            LoadingButton(
              onPressed: _navigateToWifiSetup,
              text: 'WiFi 설정',
              icon: Icons.wifi,
              backgroundColor: _isConnected ? Colors.green : Colors.grey,
              foregroundColor: Colors.white,
            ),
          ],
        ),
      ),
    );
  }
}
