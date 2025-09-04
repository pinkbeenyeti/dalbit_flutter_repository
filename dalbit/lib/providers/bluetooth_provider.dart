import 'package:flutter/material.dart';
import '../services/bluetooth_service.dart';

class BluetoothProvider extends ChangeNotifier {
  final DalbitBluetoothService _bluetoothService = DalbitBluetoothService();
  DalbitBluetoothService get bluetoothService => _bluetoothService;

  @override
  void dispose() {
    _bluetoothService.dispose();
    super.dispose();
  }
}
