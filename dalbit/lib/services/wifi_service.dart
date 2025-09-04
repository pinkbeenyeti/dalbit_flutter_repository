import 'dart:async';
import 'package:permission_handler/permission_handler.dart';
import 'package:wifi_scan/wifi_scan.dart';
import '../models/wifi_network_model.dart';

enum WiFiPermissionStatus {
  granted,
  denied,
  permanentlyDenied,
  requesting,
}

enum WiFiInitializationStatus {
  notStarted,
  checkingPermissions,
  requestingPermissions,
  scanning,
  completed,
  error,
}

class WiFiService {
  final StreamController<List<WiFiNetwork>> _networksController =
      StreamController<List<WiFiNetwork>>.broadcast();
  final StreamController<bool> _isScanningController =
      StreamController<bool>.broadcast();
  final StreamController<WiFiPermissionStatus> _permissionStatusController =
      StreamController<WiFiPermissionStatus>.broadcast();
  final StreamController<WiFiInitializationStatus>
      _initializationStatusController =
      StreamController<WiFiInitializationStatus>.broadcast();
  final StreamController<String?> _errorController =
      StreamController<String?>.broadcast();

  Timer? _scanTimer;
  List<WiFiAccessPoint> _lastScanResults = [];

  // Streams
  Stream<List<WiFiNetwork>> get networks => _networksController.stream;
  Stream<bool> get isScanning => _isScanningController.stream;
  Stream<WiFiPermissionStatus> get permissionStatus =>
      _permissionStatusController.stream;
  Stream<WiFiInitializationStatus> get initializationStatus =>
      _initializationStatusController.stream;
  Stream<String?> get errorStream => _errorController.stream;

  /// WiFi 스캔 전체 초기화 프로세스 (권한 확인 + 스캔 시작)
  Future<void> initializeWiFiScan() async {
    try {
      _initializationStatusController
          .add(WiFiInitializationStatus.checkingPermissions);
      _errorController.add(null); // 이전 에러 클리어

      // 1. 권한이 영구적으로 거부되었는지 확인
      final isPermanentlyDenied = await isPermissionPermanentlyDenied();
      if (isPermanentlyDenied) {
        _permissionStatusController.add(WiFiPermissionStatus.permanentlyDenied);
        _initializationStatusController.add(WiFiInitializationStatus.error);
        return;
      }

      // 2. 권한 요청
      _initializationStatusController
          .add(WiFiInitializationStatus.requestingPermissions);
      _permissionStatusController.add(WiFiPermissionStatus.requesting);

      final hasPermission = await requestWiFiPermissions();

      if (hasPermission) {
        _permissionStatusController.add(WiFiPermissionStatus.granted);

        // 3. WiFi 스캔 시작
        _initializationStatusController.add(WiFiInitializationStatus.scanning);
        await startWiFiScan();
        _initializationStatusController.add(WiFiInitializationStatus.completed);
      } else {
        // 권한이 다시 거부되었는지 확인
        final isNowPermanentlyDenied = await isPermissionPermanentlyDenied();
        if (isNowPermanentlyDenied) {
          _permissionStatusController
              .add(WiFiPermissionStatus.permanentlyDenied);
        } else {
          _permissionStatusController.add(WiFiPermissionStatus.denied);
        }
        _initializationStatusController.add(WiFiInitializationStatus.error);
      }
    } catch (e) {
      _errorController.add('WiFi 스캔 초기화 실패: $e');
      _initializationStatusController.add(WiFiInitializationStatus.error);
      print('WiFi initialization error: $e');
    }
  }

  /// WiFi 스캔에 필요한 권한 요청
  Future<bool> requestWiFiPermissions() async {
    try {
      final status = await Permission.locationWhenInUse.request();
      return status.isGranted;
    } catch (e) {
      print('WiFi permission request error: $e');
      return false;
    }
  }

  /// 권한이 영구적으로 거부되었는지 확인
  Future<bool> isPermissionPermanentlyDenied() async {
    try {
      final status = await Permission.locationWhenInUse.status;
      return status.isPermanentlyDenied;
    } catch (e) {
      print('Permission check error: $e');
      return false;
    }
  }

  /// WiFi 스캔 시작
  Future<void> startWiFiScan() async {
    try {
      // 이미 스캔 중이면 중복 실행 방지
      _isScanningController.add(true);

      // WiFi 스캔 가능 여부 확인
      final canScan = await WiFiScan.instance.canStartScan();
      if (canScan != CanStartScan.yes) {
        throw Exception('WiFi 스캔을 시작할 수 없습니다: $canScan');
      }

      // 스캔 시작
      final result = await WiFiScan.instance.startScan();
      if (!result) {
        throw Exception('WiFi 스캔 시작 실패');
      }

      // 스캔 완료까지 대기 (최대 10초)
      int waitCount = 0;
      while (waitCount < 100) {
        final scanResults = await WiFiScan.instance.getScannedResults();
        if (scanResults.isNotEmpty) {
          _lastScanResults = scanResults;
          _updateNetworksList();
          break;
        }
        await Future.delayed(const Duration(milliseconds: 100));
        waitCount++;
      }
    } catch (e) {
      print('WiFi scan error: $e');
      _networksController.addError(e);
    } finally {
      _isScanningController.add(false);
    }
  }

  /// 스캔 결과를 WiFiNetwork 모델로 변환하여 스트림에 추가
  void _updateNetworksList() {
    final networks = <WiFiNetwork>[];
    final seenSSIDs = <String>{};

    // SSID가 같은 네트워크는 신호가 강한 것만 선택
    for (final accessPoint in _lastScanResults) {
      if (accessPoint.ssid.isEmpty) continue; // 빈 SSID 제외

      if (seenSSIDs.contains(accessPoint.ssid)) {
        // 이미 있는 SSID면 신호가 더 강한지 확인
        final existingIndex =
            networks.indexWhere((n) => n.ssid == accessPoint.ssid);
        if (existingIndex >= 0 &&
            accessPoint.level > networks[existingIndex].level) {
          networks[existingIndex] = WiFiNetwork.fromAccessPoint(accessPoint);
        }
      } else {
        seenSSIDs.add(accessPoint.ssid);
        networks.add(WiFiNetwork.fromAccessPoint(accessPoint));
      }
    }

    // 신호 강도순으로 정렬
    networks.sort((a, b) => b.level.compareTo(a.level));

    _networksController.add(networks);
  }

  /// 자원 정리
  void dispose() {
    _scanTimer?.cancel();
    _networksController.close();
    _isScanningController.close();
    _permissionStatusController.close();
    _initializationStatusController.close();
    _errorController.close();
  }
}
