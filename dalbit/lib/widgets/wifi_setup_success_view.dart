import 'package:flutter/material.dart';
import '../models/wifi_network_model.dart';

/// WiFi 설정 완료 후 표시되는 성공 화면 위젯
class WiFiSetupSuccessView extends StatelessWidget {
  final WiFiNetwork? network;
  final VoidCallback? onBackPressed;

  const WiFiSetupSuccessView({
    super.key,
    this.network,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 80,
            ),
          ),
          const SizedBox(height: 32),
          const Text(
            'WiFi 설정 완료!',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.wifi, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        network?.ssid ?? 'Unknown Network',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '기기가 WiFi 네트워크에 연결을 시도합니다.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: onBackPressed,
            icon: const Icon(Icons.arrow_back),
            label: const Text('돌아가기'),
            style: FilledButton.styleFrom(
              minimumSize: const Size(200, 48),
              backgroundColor: Colors.green,
            ),
          ),
        ],
      ),
    );
  }
}
