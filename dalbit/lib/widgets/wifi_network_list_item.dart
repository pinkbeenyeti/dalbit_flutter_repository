import 'package:flutter/material.dart';
import '../models/wifi_network_model.dart';
import 'signal_strength_indicator.dart';

/// WiFi 네트워크 목록에서 사용하는 개별 아이템 위젯
class WiFiNetworkListItem extends StatelessWidget {
  final WiFiNetwork network;
  final bool isSelected;
  final VoidCallback? onTap;

  const WiFiNetworkListItem({
    super.key,
    required this.network,
    this.isSelected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      elevation: isSelected ? 8 : 2,
      color: isSelected ? Theme.of(context).colorScheme.primaryContainer : null,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16.0,
          vertical: 8.0,
        ),
        leading: Icon(
          network.securityIcon,
          color: network.isSecure ? Colors.orange : Colors.green,
          size: 28,
        ),
        title: Text(
          network.ssid,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 16,
          ),
        ),
        subtitle: Row(
          children: [
            Text(network.securityDisplayName),
            const SizedBox(width: 8),
            Text(
              '${network.frequency}MHz',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // 신호 강도 표시
            SignalStrengthIndicator(
              strength: network.signalStrength,
            ),
            const SizedBox(width: 8),
            if (isSelected)
              const Icon(
                Icons.check_circle,
                color: Colors.green,
                size: 24,
              ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
