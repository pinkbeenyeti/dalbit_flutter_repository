import 'package:flutter/material.dart';
import 'package:wifi_scan/wifi_scan.dart';

class WiFiNetwork {
  final String ssid;
  final String bssid;
  final int level; // 신호 강도
  final int frequency;
  final String capabilities; // 보안 타입 정보
  final bool isSecure;
  final String securityType;

  WiFiNetwork({
    required this.ssid,
    required this.bssid,
    required this.level,
    required this.frequency,
    required this.capabilities,
    required this.isSecure,
    required this.securityType,
  });

  // WiFiAccessPoint에서 WiFiNetwork로 변환하는 팩토리 생성자
  factory WiFiNetwork.fromAccessPoint(WiFiAccessPoint accessPoint) {
    final capabilities = accessPoint.capabilities;
    final isSecure = capabilities.isNotEmpty &&
        (capabilities.contains('WPA') ||
            capabilities.contains('WEP') ||
            capabilities.contains('WPS'));

    String securityType = '개방';
    if (isSecure) {
      if (capabilities.contains('WPA3')) {
        securityType = 'WPA3';
      } else if (capabilities.contains('WPA2')) {
        securityType = 'WPA2';
      } else if (capabilities.contains('WPA')) {
        securityType = 'WPA';
      } else if (capabilities.contains('WEP')) {
        securityType = 'WEP';
      }
    }

    return WiFiNetwork(
      ssid: accessPoint.ssid,
      bssid: accessPoint.bssid,
      level: accessPoint.level,
      frequency: accessPoint.frequency,
      capabilities: capabilities,
      isSecure: isSecure,
      securityType: securityType,
    );
  }

  // 신호 강도를 바 형태로 표시하기 위한 메서드
  int get signalStrength {
    if (level >= -50) return 4;
    if (level >= -60) return 3;
    if (level >= -70) return 2;
    if (level >= -80) return 1;
    return 0;
  }

  // 보안 타입 아이콘
  IconData get securityIcon {
    if (!isSecure) return Icons.wifi;
    if (capabilities.contains('WPA3')) return Icons.wifi_lock;
    if (capabilities.contains('WPA2')) return Icons.wifi_lock;
    if (capabilities.contains('WPA')) return Icons.wifi_lock;
    if (capabilities.contains('WEP')) return Icons.wifi_lock;
    return Icons.wifi_lock;
  }

  // 보안 타입 표시
  String get securityDisplayName {
    if (!isSecure) return '개방';
    if (capabilities.contains('WPA3')) return 'WPA3';
    if (capabilities.contains('WPA2')) return 'WPA2';
    if (capabilities.contains('WPA')) return 'WPA';
    if (capabilities.contains('WEP')) return 'WEP';
    return '보안';
  }
}
