import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;
import 'package:provider/provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../providers/bluetooth_provider.dart';
import '../providers/wifi_provider.dart';
import '../screens/device_control_screen.dart';
import '../services/wifi_service.dart';
import '../models/wifi_network_model.dart';
import '../widgets/widgets.dart';

class WiFiSetupScreen extends StatefulWidget {
  final fbp.BluetoothDevice device;

  const WiFiSetupScreen({super.key, required this.device});

  @override
  State<WiFiSetupScreen> createState() => _WiFiSetupScreenState();
}

class _WiFiSetupScreenState extends State<WiFiSetupScreen> {
  final _passwordController = TextEditingController();
  bool _isSending = false;
  bool _showBottomActions = true;

  @override
  void initState() {
    super.initState();
    // Provider를 통해 WiFi 초기화 시작
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final wifiProvider = Provider.of<WiFiProvider>(context, listen: false);
      wifiProvider.initializeWiFi();
      _setupWiFiProviderListeners();
    });
  }

  void _setupWiFiProviderListeners() {
    final wifiProvider = Provider.of<WiFiProvider>(context, listen: false);

    // 권한 상태 구독
    wifiProvider.permissionStatusStream.listen((status) {
      if (!mounted) return;

      switch (status) {
        case WiFiPermissionStatus.permanentlyDenied:
          _showSettingsDialog();
          break;
        case WiFiPermissionStatus.denied:
          _showPermissionDialog();
          break;
        case WiFiPermissionStatus.granted:
          // 권한 허용됨 - 별도 처리 불필요 (스캔 자동 진행)
          break;
        case WiFiPermissionStatus.requesting:
          // 권한 요청 중 - 로딩 상태는 다른 스트림에서 처리
          break;
      }
    });

    // 에러 상태 구독
    wifiProvider.errorStream.listen((error) {
      if (!mounted || error == null) return;
      _showErrorDialog('오류', error);
    });
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('WiFi 권한 필요'),
        content: const Text(
          'WiFi 네트워크를 스캔하려면 위치 권한이 필요합니다.\n'
          '권한을 허용해주세요.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 화면 종료
            },
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              // WiFi 권한 요청을 다시 시도
              final wifiProvider =
                  Provider.of<WiFiProvider>(context, listen: false);
              wifiProvider.initializeWiFi();
            },
            child: const Text('권한 허용'),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('권한 설정 필요'),
        content: const Text(
          'WiFi 스캔을 위해서는 위치 권한이 필요합니다.\n\n'
          '앱 설정에서 위치 권한을 허용해주세요.\n\n'
          '설정 > 앱 > DALBIT > 권한 > 위치',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 화면 종료
            },
            child: const Text('나중에'),
          ),
          FilledButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await openAppSettings();
              // 설정에서 돌아온 후 다시 확인
              await Future.delayed(const Duration(seconds: 1));
              final wifiProvider =
                  Provider.of<WiFiProvider>(context, listen: false);
              wifiProvider.initializeWiFi();
            },
            child: const Text('설정으로 이동'),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // 화면 종료
            },
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_showBottomActions,
      onPopInvoked: (bool didPop) {
        if (didPop) return;

        // 하단 액션이 보이는 상태에서 뒤로가기를 누르면 하단 영역만 숨김
        if (_showBottomActions) {
          setState(() {
            _showBottomActions = false;
          });
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('WiFi 설정'),
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
        ),
        body: _buildMainContent(),
      ),
    );
  }

  Widget _buildMainContent() {
    return Column(
      children: [
        // 기기 정보 카드
        Container(
          margin: const EdgeInsets.all(16.0),
          child: DeviceInfoCard(
            device: widget.device,
            trailing: const Icon(Icons.check_circle, color: Colors.green),
          ),
        ),

        // WiFi 네트워크 목록 (스크롤 가능 영역)
        Expanded(child: _buildWiFiList()),

        // 하단 고정 액션 영역 (조건부 표시)
        if (_showBottomActions) _buildBottomActions(),
      ],
    );
  }

  Widget _buildWiFiList() {
    return Column(
      children: [
        // 헤더
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              const Icon(Icons.wifi, color: Colors.green),
              const SizedBox(width: 8),
              const Text(
                '사용 가능한 WiFi 네트워크',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Consumer<WiFiProvider>(
                builder: (context, wifiProvider, child) {
                  return StreamBuilder<bool>(
                    stream: wifiProvider.isScanningStream,
                    builder: (context, snapshot) {
                      final isScanning = snapshot.data ?? false;
                      return WiFiScanRefreshButton(
                        isScanning: isScanning,
                        onRefresh: _refreshWiFiList,
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),

        const Divider(height: 1),

        // WiFi 목록
        Expanded(
          child: Consumer<WiFiProvider>(
            builder: (context, wifiProvider, child) {
              return StreamBuilder<List<WiFiNetwork>>(
                stream: wifiProvider.networksStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text('WiFi 네트워크를 검색하는 중...'),
                        ],
                      ),
                    );
                  }

                  final networks = snapshot.data ?? [];

                  if (networks.isEmpty) {
                    return EmptyStateWidget.wifiScan();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(
                      left: 16.0,
                      right: 16.0,
                      bottom: 16.0,
                    ),
                    itemCount: networks.length,
                    itemBuilder: (context, index) {
                      final network = networks[index];
                      final isSelected =
                          wifiProvider.selectedNetwork?.ssid == network.ssid;

                      return WiFiNetworkListItem(
                        network: network,
                        isSelected: isSelected,
                        onTap: () => _selectNetwork(network),
                      );
                    },
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // 하단 고정 액션 영역
  Widget _buildBottomActions() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.black,
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 선택된 네트워크의 비밀번호 입력 (보안 네트워크만)
                Consumer<WiFiProvider>(
                  builder: (context, wifiProvider, child) {
                    if (wifiProvider.selectedNetwork != null &&
                        wifiProvider.selectedNetwork!.isSecure) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 16.0),
                        child: WiFiPasswordInputCard(
                          network: wifiProvider.selectedNetwork!,
                          passwordController: _passwordController,
                          onSubmit: _sendWiFiSettings,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),

                // 연결 버튼
                Consumer<WiFiProvider>(
                  builder: (context, wifiProvider, child) {
                    if (wifiProvider.selectedNetwork != null) {
                      return SizedBox(
                        width: double.infinity,
                        child: LoadingButton(
                          onPressed: _isSending ? null : _sendWiFiSettings,
                          text: _isSending ? 'WiFi 연결 중...' : 'WiFi 설정 전송',
                          isLoading: _isSending,
                          icon: Icons.send,
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _selectNetwork(WiFiNetwork network) {
    final wifiProvider = Provider.of<WiFiProvider>(context, listen: false);
    wifiProvider.selectNetwork(network);
    _passwordController.clear();

    // WiFi 네트워크 선택 시 하단 액션 영역 다시 표시
    setState(() {
      _showBottomActions = true;
    });
  }

  Future<void> _refreshWiFiList() async {
    try {
      final wifiProvider = Provider.of<WiFiProvider>(context, listen: false);
      await wifiProvider.refreshWiFiScan();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('WiFi 스캔 실패: $e'),
            action: SnackBarAction(
              label: '다시 시도',
              onPressed: _refreshWiFiList,
            ),
          ),
        );
      }
    }
  }

  Future<void> _sendWiFiSettings() async {
    final wifiProvider = Provider.of<WiFiProvider>(context, listen: false);
    final selectedNetwork = wifiProvider.selectedNetwork;

    if (selectedNetwork == null) return;

    // 보안 네트워크인데 비밀번호가 없으면 경고
    if (selectedNetwork.isSecure && _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('보안이 설정된 네트워크는 비밀번호가 필요합니다'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isSending = true;
    });

    try {
      final bluetoothProvider =
          Provider.of<BluetoothProvider>(context, listen: false);

      final ssid = selectedNetwork.ssid;
      final password = _passwordController.text;

      // WiFi 설정 전송
      final success =
          await bluetoothProvider.bluetoothService.sendWifiCredentials(
        widget.device,
        ssid,
        password,
      );

      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('WiFi 설정 전송에 실패했습니다'),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      // WiFi 연결 완료 응답 대기
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('WiFi 설정을 전송했습니다. 연결을 확인하는 중...'),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 2),
          ),
        );
      }

      final connectionSuccess = await bluetoothProvider.bluetoothService
          .waitForWifiConnectionResponse(widget.device);

      if (connectionSuccess) {
        // WiFi 연결 성공 시 기기 조작 스크린으로 이동
        if (mounted) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DeviceControlScreen(device: widget.device),
            ),
          );
        }
      } else {
        // WiFi 연결 실패 또는 타임아웃
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('WiFi 연결에 실패했습니다. 설정을 확인하고 다시 시도해주세요.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('오류 발생: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isSending = false;
      });
    }
  }

  @override
  void dispose() {
    _passwordController.dispose();
    // Provider는 main.dart에서 관리되므로 여기서 dispose하지 않음
    super.dispose();
  }
}
