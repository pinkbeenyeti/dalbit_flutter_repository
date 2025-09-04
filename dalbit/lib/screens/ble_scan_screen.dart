import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'device_detail_screen.dart';
import '../providers/bluetooth_provider.dart';
import '../widgets/widgets.dart';

class BLEScanScreen extends StatefulWidget {
  const BLEScanScreen({super.key});

  @override
  State<BLEScanScreen> createState() => _BLEScanScreenState();
}

class _BLEScanScreenState extends State<BLEScanScreen> {
  @override
  void initState() {
    super.initState();
    // 화면 진입시 자동으로 스캔 시작
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScan();
    });
  }

  void _startScan() async {
    try {
      final bluetoothProvider =
          Provider.of<BluetoothProvider>(context, listen: false);
      await bluetoothProvider.bluetoothService.startScan();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('스캔 시작 실패: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopScan() async {
    final bluetoothProvider =
        Provider.of<BluetoothProvider>(context, listen: false);
    await bluetoothProvider.bluetoothService.stopScan();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('DALBIT 기기 검색'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          Consumer<BluetoothProvider>(
            builder: (context, provider, child) {
              return StreamBuilder<bool>(
                stream: provider.bluetoothService.scanState,
                builder: (context, snapshot) {
                  final isScanning = snapshot.data ?? false;
                  return IconButton(
                    onPressed: isScanning ? _stopScan : _startScan,
                    icon: Icon(isScanning ? Icons.stop : Icons.refresh),
                    tooltip: isScanning ? '스캔 중지' : '다시 스캔',
                  );
                },
              );
            },
          ),
        ],
      ),
      body: Consumer<BluetoothProvider>(
        builder: (context, bluetoothProvider, child) {
          // 블루투스 어댑터 상태 확인
          return StreamBuilder<BluetoothAdapterState>(
            stream: FlutterBluePlus.adapterState,
            initialData: BluetoothAdapterState.unknown,
            builder: (c, snapshot) {
              final state = snapshot.data;
              if (state == BluetoothAdapterState.off) {
                return EmptyStateWidget.bluetoothOff(
                  onTurnOn: () => FlutterBluePlus.turnOn(),
                );
              }

              // 스캔 상태 스트림 빌더 추가
              return StreamBuilder<bool>(
                stream: bluetoothProvider.bluetoothService.scanState,
                initialData: false,
                builder: (context, scanSnapshot) {
                  final isScanning = scanSnapshot.data ?? false;

                  return StreamBuilder<List<BluetoothDevice>>(
                    stream: bluetoothProvider.bluetoothService.dalbitDevices,
                    initialData: const [],
                    builder: (context, devicesSnapshot) {
                      final devices = devicesSnapshot.data ?? [];

                      // 메인 스캔 화면
                      return Column(
                        children: [
                          // 상태 정보 카드
                          BluetoothStatusIndicator(
                            state: state ?? BluetoothAdapterState.unknown,
                            isScanning: isScanning,
                            deviceCount: devices.length,
                          ),

                          // 기기 목록
                          Expanded(
                            child: devices.isEmpty && !isScanning
                                ? EmptyStateWidget.bleScan()
                                : RefreshIndicator(
                                    onRefresh: () async {
                                      await _stopScan();
                                      await Future.delayed(
                                          const Duration(seconds: 1));
                                      _startScan();
                                    },
                                    child: ListView.builder(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16),
                                      itemCount: devices.length,
                                      itemBuilder: (context, index) {
                                        final device = devices[index];
                                        return DeviceListItem(
                                          device: device,
                                          onTap: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) =>
                                                    DeviceDetailScreen(
                                                        device: device),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                    ),
                                  ),
                          ),
                        ],
                      );
                    },
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: Consumer<BluetoothProvider>(
        builder: (context, bluetoothProvider, child) {
          return StreamBuilder<bool>(
            stream: bluetoothProvider.bluetoothService.scanState,
            initialData: false,
            builder: (context, snapshot) {
              final isScanning = snapshot.data ?? false;

              return FloatingActionButton(
                onPressed: isScanning ? _stopScan : _startScan,
                backgroundColor:
                    isScanning ? Colors.red.shade400 : Colors.blue.shade400,
                child: Icon(
                  isScanning ? Icons.stop : Icons.search,
                  color: Colors.white,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
