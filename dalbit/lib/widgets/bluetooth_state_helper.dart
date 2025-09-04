import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

/// 블루투스 어댑터 상태에 따른 UI 요소들을 제공하는 헬퍼 클래스
class BluetoothStateHelper {
  /// 어댑터 상태에 따른 아이콘 반환
  static IconData getAdapterStateIcon(BluetoothAdapterState state) {
    switch (state) {
      case BluetoothAdapterState.unknown:
        return Icons.help_outline;
      case BluetoothAdapterState.unavailable:
        return Icons.bluetooth_disabled;
      case BluetoothAdapterState.unauthorized:
        return Icons.lock_outline;
      case BluetoothAdapterState.turningOn:
        return Icons.bluetooth_searching;
      case BluetoothAdapterState.on:
        return Icons.bluetooth;
      case BluetoothAdapterState.turningOff:
        return Icons.bluetooth_searching;
      case BluetoothAdapterState.off:
        return Icons.bluetooth_disabled;
    }
  }

  /// 어댑터 상태에 따른 색상 반환
  static Color getAdapterStateColor(BluetoothAdapterState state) {
    switch (state) {
      case BluetoothAdapterState.unknown:
        return Colors.grey;
      case BluetoothAdapterState.unavailable:
        return Colors.red;
      case BluetoothAdapterState.unauthorized:
        return Colors.orange;
      case BluetoothAdapterState.turningOn:
        return Colors.amber;
      case BluetoothAdapterState.on:
        return Colors.green;
      case BluetoothAdapterState.turningOff:
        return Colors.amber;
      case BluetoothAdapterState.off:
        return Colors.red;
    }
  }

  /// 어댑터 상태에 따른 텍스트 반환
  static String getAdapterStateText(BluetoothAdapterState state) {
    switch (state) {
      case BluetoothAdapterState.unknown:
        return '상태 불명';
      case BluetoothAdapterState.unavailable:
        return '블루투스 비지원';
      case BluetoothAdapterState.unauthorized:
        return '권한 없음';
      case BluetoothAdapterState.turningOn:
        return '켜는 중...';
      case BluetoothAdapterState.on:
        return '켜져 있음';
      case BluetoothAdapterState.turningOff:
        return '끄는 중...';
      case BluetoothAdapterState.off:
        return '꺼져 있음';
    }
  }
}
