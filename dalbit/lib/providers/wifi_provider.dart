import 'package:flutter/material.dart';
import '../services/wifi_service.dart';
import '../models/wifi_network_model.dart';

class WiFiProvider extends ChangeNotifier {
  final WiFiService _wifiService = WiFiService();

  // WiFi 관련 상태들
  List<WiFiNetwork> _networkList = [];
  bool _isScanningState = false;
  WiFiPermissionStatus _permissionState = WiFiPermissionStatus.requesting;
  WiFiInitializationStatus _initializationState =
      WiFiInitializationStatus.notStarted;
  String? _lastError;
  WiFiNetwork? _selectedNetwork;

  // Getters - Provider 상태
  List<WiFiNetwork> get networkList => _networkList;
  bool get isScanningState => _isScanningState;
  WiFiPermissionStatus get permissionState => _permissionState;
  WiFiInitializationStatus get initializationState => _initializationState;
  String? get lastError => _lastError;
  WiFiNetwork? get selectedNetwork => _selectedNetwork;

  // WiFiService 스트림 직접 노출 (StreamBuilder 사용시)
  Stream<List<WiFiNetwork>> get networksStream => _wifiService.networks;
  Stream<bool> get isScanningStream => _wifiService.isScanning;
  Stream<WiFiPermissionStatus> get permissionStatusStream =>
      _wifiService.permissionStatus;
  Stream<WiFiInitializationStatus> get initializationStatusStream =>
      _wifiService.initializationStatus;
  Stream<String?> get errorStream => _wifiService.errorStream;

  WiFiProvider() {
    _setupServiceListeners();
  }

  void _setupServiceListeners() {
    // 네트워크 목록 구독
    _wifiService.networks.listen((networks) {
      _networkList = networks;
      notifyListeners();
    });

    // 스캔 상태 구독
    _wifiService.isScanning.listen((scanning) {
      _isScanningState = scanning;
      notifyListeners();
    });

    // 권한 상태 구독
    _wifiService.permissionStatus.listen((status) {
      _permissionState = status;
      notifyListeners();
    });

    // 초기화 상태 구독
    _wifiService.initializationStatus.listen((status) {
      _initializationState = status;
      notifyListeners();
    });

    // 에러 상태 구독
    _wifiService.errorStream.listen((error) {
      _lastError = error;
      notifyListeners();
    });
  }

  /// WiFi 초기화 시작
  Future<void> initializeWiFi() async {
    try {
      await _wifiService.initializeWiFiScan();
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
    }
  }

  /// WiFi 스캔 새로고침
  Future<void> refreshWiFiScan() async {
    try {
      await _wifiService.startWiFiScan();
    } catch (e) {
      _lastError = e.toString();
      notifyListeners();
    }
  }

  /// 네트워크 선택
  void selectNetwork(WiFiNetwork? network) {
    _selectedNetwork = network;
    notifyListeners();
  }

  /// 에러 클리어
  void clearError() {
    _lastError = null;
    notifyListeners();
  }

  /// 권한이 영구적으로 거부되었는지 확인
  Future<bool> isPermissionPermanentlyDenied() async {
    return await _wifiService.isPermissionPermanentlyDenied();
  }

  /// WiFi 권한 요청
  Future<bool> requestWiFiPermissions() async {
    return await _wifiService.requestWiFiPermissions();
  }

  @override
  void dispose() {
    _wifiService.dispose();
    super.dispose();
  }
}
