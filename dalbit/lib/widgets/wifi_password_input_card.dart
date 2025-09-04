import 'package:flutter/material.dart';
import '../models/wifi_network_model.dart';

/// WiFi 네트워크 비밀번호 입력 카드 위젯
class WiFiPasswordInputCard extends StatefulWidget {
  final WiFiNetwork network;
  final TextEditingController passwordController;
  final VoidCallback? onSubmit;

  const WiFiPasswordInputCard({
    super.key,
    required this.network,
    required this.passwordController,
    this.onSubmit,
  });

  @override
  State<WiFiPasswordInputCard> createState() => _WiFiPasswordInputCardState();
}

class _WiFiPasswordInputCardState extends State<WiFiPasswordInputCard> {
  bool _isPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    widget.network.securityIcon,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${widget.network.ssid} 비밀번호',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: widget.passwordController,
                obscureText: !_isPasswordVisible,
                decoration: InputDecoration(
                  labelText: 'WiFi 비밀번호',
                  hintText: '비밀번호를 입력하세요',
                  prefixIcon: const Icon(Icons.lock),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _isPasswordVisible
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _isPasswordVisible = !_isPasswordVisible;
                      });
                    },
                  ),
                  border: const OutlineInputBorder(),
                  filled: true,
                ),
                onFieldSubmitted: (_) => widget.onSubmit?.call(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
