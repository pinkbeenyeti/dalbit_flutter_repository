import 'dart:async';
import 'dart:convert';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;
import 'package:permission_handler/permission_handler.dart';

class DalbitBluetoothService {
  // ESP32에서 정의한 UUID들
  static const String SERVICE_UUID = "A0B1C2D3-E4F5-6789-ABCD-EF0123456789";
  static const String WIFI_CHAR_UUID = "A0B1C2D3-E4F5-6789-ABCD-EF0123456791";
  static const String REGISTER_CHAR_UUID =
      "A0B1C2D3-E4F5-6789-ABCD-EF0123456790";
  static const String STATUS_CHAR_UUID = "A0B1C2D3-E4F5-6789-ABCD-EF0123456792";
  static const String NOTIFY_CHAR_UUID = "A0B1C2D3-E4F5-6789-ABCD-EF0123456793";

  // 스캔 상태 스트림
  final StreamController<bool> _scanStateController =
      StreamController<bool>.broadcast();
  Stream<bool> get scanState => _scanStateController.stream;

  // DALBIT 디바이스 목록 스트림
  final StreamController<List<fbp.BluetoothDevice>> _devicesController =
      StreamController<List<fbp.BluetoothDevice>>.broadcast();
  Stream<List<fbp.BluetoothDevice>> get dalbitDevices =>
      _devicesController.stream;

  final List<fbp.BluetoothDevice> _discoveredDevices = [];
  bool _isScanning = false;

  /// BLE 권한 요청 및 확인
  Future<bool> requestPermissions() async {
    try {
      // Android 12+ 권한
      Map<Permission, PermissionStatus> permissions = await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
      ].request();

      bool allGranted = true;

      for (var entry in permissions.entries) {
        if (entry.value != PermissionStatus.granted) {
          print('권한 거부됨: ${entry.key}');
          allGranted = false;
        }
      }

      if (!allGranted) {
        print('일부 권한이 거부되었습니다. 앱 설정에서 권한을 허용해주세요.');
      }

      return allGranted;
    } catch (e) {
      print('권한 요청 오류: $e');
      return false;
    }
  }

  /// Bluetooth 어댑터 상태 확인
  Future<bool> isBluetoothEnabled() async {
    try {
      final adapterState = await fbp.FlutterBluePlus.adapterState.first;
      return adapterState == fbp.BluetoothAdapterState.on;
    } catch (e) {
      print('Bluetooth 상태 확인 오류: $e');
      return false;
    }
  }

  /// DALBIT 디바이스 스캔 시작
  Future<void> startScan() async {
    if (_isScanning) return;

    try {
      print('권한 확인 중...');

      // 권한 확인 및 요청
      if (!await requestPermissions()) {
        print('권한이 거부되었습니다. 설정에서 블루투스 권한을 허용해주세요.');
        throw Exception('Bluetooth 권한이 필요합니다. 설정 > 앱 > DALBIT > 권한에서 허용해주세요.');
      }

      print('Bluetooth 상태 확인 중...');

      // Bluetooth 활성화 확인
      if (!await isBluetoothEnabled()) {
        print('Bluetooth가 비활성화되어 있습니다.');
        throw Exception('Bluetooth를 활성화해주세요');
      }

      _isScanning = true;
      _scanStateController.add(true);
      _discoveredDevices.clear();

      print('DALBIT 디바이스 스캔 시작...');

      // 스캔 결과 리스너
      fbp.FlutterBluePlus.scanResults.listen((results) {
        for (fbp.ScanResult result in results) {
          final device = result.device;
          final deviceName = device.platformName;

          // DALBIT_FAIRYTALE로 시작하는 디바이스 필터링
          if (deviceName.isNotEmpty &&
              (deviceName.toUpperCase().contains('DALBIT_FAIRYTALE'))) {
            if (!_discoveredDevices.any((d) => d.remoteId == device.remoteId)) {
              _discoveredDevices.add(device);
              print(
                  'DALBIT 디바이스 발견: $deviceName (${device.remoteId}) RSSI: ${result.rssi}');
            }
          }
        }
        _devicesController.add(List.from(_discoveredDevices));
      });

      // 스캔 시작 (30초 타임아웃)
      await fbp.FlutterBluePlus.startScan(
        timeout: const Duration(seconds: 30),
        androidUsesFineLocation: true,
      );
    } catch (e) {
      print('스캔 시작 오류: $e');
      _isScanning = false;
      _scanStateController.add(false);
      rethrow;
    }
  }

  /// 스캔 중지
  Future<void> stopScan() async {
    try {
      await fbp.FlutterBluePlus.stopScan();
      _isScanning = false;
      _scanStateController.add(false);
      print('스캔 중지됨');
    } catch (e) {
      print('스캔 중지 오류: $e');
    }
  }

  /// 디바이스에 연결
  Future<bool> connectToDevice(fbp.BluetoothDevice device) async {
    try {
      print('${device.platformName}에 연결 시도 중...');

      await device.connect(
        timeout: const Duration(seconds: 15),
        mtu: null,
      );

      // 연결 안정화를 위해 잠시 대기
      await Future.delayed(Duration(seconds: 2));

      print('${device.platformName}에 연결됨');
      return true;
    } catch (e) {
      print('연결 오류: $e');
      return false;
    }
  }

  /// UUID 비교 함수
  bool uuidEquals(String uuid1, String uuid2) {
    String clean1 = uuid1.replaceAll('-', '').toUpperCase();
    String clean2 = uuid2.replaceAll('-', '').toUpperCase();
    return clean1 == clean2;
  }

  /// WiFi 크리덴셜을 JSON 형식으로 시도하여 전송
  Future<bool> sendWifiCredentials(
      fbp.BluetoothDevice device, String ssid, String password) async {
    try {
      Map<String, String> credentials = {
        "action": "connect",
        "ssid": ssid,
        "password": password
      };

      String jsonString = jsonEncode(credentials);
      List<int> bytes = utf8.encode(jsonString);

      return await _sendDataToWifiCharacteristic(device, bytes, 'JSON');
    } catch (e) {
      return false;
    }
  }

  /// WiFi 특성에 데이터 전송 (공통 로직)
  Future<bool> _sendDataToWifiCharacteristic(
      fbp.BluetoothDevice device, List<int> bytes, String formatName) async {
    try {
      // 디바이스 연결 상태를 올바르게 확인
      fbp.BluetoothConnectionState connectionState;
      try {
        connectionState = await device.connectionState.first;
      } catch (e) {
        // 연결 시도
        bool connected = await connectToDevice(device);
        if (!connected) {
          return false;
        }
        connectionState = fbp.BluetoothConnectionState.connected;
      }

      // 연결되어 있지 않다면 연결 시도
      if (connectionState != fbp.BluetoothConnectionState.connected) {
        bool connected = await connectToDevice(device);
        if (!connected) {
          return false;
        }
      }

      // MTU 크기 먼저 협상 시도
      try {
        await device.requestMtu(512);
        await Future.delayed(Duration(milliseconds: 100));
      } catch (e) {
        // MTU 요청 실패 무시
      }

      List<fbp.BluetoothService> services = await device.discoverServices();

      // DALBIT 서비스 찾기
      for (fbp.BluetoothService service in services) {
        if (uuidEquals(service.uuid.toString(), SERVICE_UUID)) {
          // WiFi 특성 찾기
          for (fbp.BluetoothCharacteristic characteristic
              in service.characteristics) {
            if (uuidEquals(characteristic.uuid.toString(), WIFI_CHAR_UUID)) {
              // 쓰기 권한 확인
              if (!characteristic.properties.write &&
                  !characteristic.properties.writeWithoutResponse) {
                return false;
              }

              // MTU 크기 확인 및 데이터 전송
              int mtu = await device.mtu.first;
              int maxPayload = mtu - 3;

              if (bytes.length > maxPayload) {
                return await _sendDataInChunks(
                    characteristic, bytes, maxPayload);
              } else {
                return await _sendSinglePacket(characteristic, bytes);
              }
            }
          }

          return false;
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// 단일 패킷 전송
  Future<bool> _sendSinglePacket(
      fbp.BluetoothCharacteristic characteristic, List<int> bytes) async {
    try {
      if (characteristic.properties.writeWithoutResponse) {
        await characteristic.write(bytes, withoutResponse: true);
      } else if (characteristic.properties.write) {
        await characteristic.write(bytes, withoutResponse: false);
      } else {
        return false;
      }

      await Future.delayed(Duration(milliseconds: 100));
      return true;
    } catch (e) {
      return false;
    }
  }

  /// 데이터를 청크로 나누어 전송
  Future<bool> _sendDataInChunks(fbp.BluetoothCharacteristic characteristic,
      List<int> data, int chunkSize) async {
    try {
      int totalChunks = (data.length / chunkSize).ceil();

      for (int i = 0; i < totalChunks; i++) {
        int start = i * chunkSize;
        int end =
            (start + chunkSize > data.length) ? data.length : start + chunkSize;

        List<int> chunk = data.sublist(start, end);

        if (characteristic.properties.writeWithoutResponse) {
          await characteristic.write(chunk, withoutResponse: true);
        } else if (characteristic.properties.write) {
          await characteristic.write(chunk, withoutResponse: false);
        } else {
          return false;
        }

        await Future.delayed(Duration(milliseconds: 50));
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// WiFi 연결 완료 응답 대기
  Future<bool> waitForWifiConnectionResponse(fbp.BluetoothDevice device,
      {Duration timeout = const Duration(seconds: 30)}) async {
    try {
      // 디바이스 연결 확인
      fbp.BluetoothConnectionState connectionState;
      try {
        connectionState = await device.connectionState.first;
      } catch (e) {
        return false;
      }

      if (connectionState != fbp.BluetoothConnectionState.connected) {
        return false;
      }

      // 서비스 찾기
      List<fbp.BluetoothService> services = await device.discoverServices();

      for (fbp.BluetoothService service in services) {
        if (uuidEquals(service.uuid.toString(), SERVICE_UUID)) {
          // Notify 특성 찾기
          for (fbp.BluetoothCharacteristic characteristic
              in service.characteristics) {
            if (uuidEquals(characteristic.uuid.toString(), NOTIFY_CHAR_UUID)) {
              // 알림 구독 가능한지 확인
              if (!characteristic.properties.notify &&
                  !characteristic.properties.indicate) {
                return false;
              }

              // 알림 구독
              await characteristic.setNotifyValue(true);

              // 응답 대기
              final completer = Completer<bool>();
              StreamSubscription? subscription;

              subscription = characteristic.lastValueStream.listen((value) {
                try {
                  if (value.isNotEmpty) {
                    String response = utf8.decode(value);
                    Map<String, dynamic> data = jsonDecode(response);

                    // WiFi 연결 상태 확인
                    if (data['wifi'] == 'connected') {
                      subscription?.cancel();
                      if (!completer.isCompleted) {
                        completer.complete(true);
                      }
                    } else if (data['wifi'] == 'failed') {
                      subscription?.cancel();
                      if (!completer.isCompleted) {
                        completer.complete(false);
                      }
                    }
                  }
                } catch (e) {
                  // JSON 파싱 에러 무시하고 계속 대기
                }
              });

              // 타임아웃 처리
              Future.delayed(timeout, () {
                subscription?.cancel();
                if (!completer.isCompleted) {
                  completer.complete(false);
                }
              });

              bool result = await completer.future;

              // 알림 구독 해제
              try {
                await characteristic.setNotifyValue(false);
              } catch (e) {
                // 구독 해제 실패 무시
              }

              return result;
            }
          }
        }
      }

      return false;
    } catch (e) {
      return false;
    }
  }

  /// 리소스 정리
  void dispose() {
    stopScan();
    _scanStateController.close();
    _devicesController.close();
  }
}
