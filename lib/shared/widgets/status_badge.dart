import 'package:flutter/material.dart';
import 'package:quickdrop/shared/device_model.dart';

class StatusBadge extends StatelessWidget {
  final ConnectionStatus status;
  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (Color color, String label) = switch (status) {
      ConnectionStatus.online => (Colors.green, '在线'),
      ConnectionStatus.offline => (Colors.grey, '离线'),
      ConnectionStatus.transferring => (Colors.blue, '传输中'),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(color: color, fontSize: 12)),
      ],
    );
  }
}
