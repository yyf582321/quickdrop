import 'package:flutter/material.dart';
import 'package:quickdrop/shared/device_model.dart';
import 'status_badge.dart';

class DeviceCard extends StatelessWidget {
  final DeviceInfo device;
  final VoidCallback? onTap;
  const DeviceCard({super.key, required this.device, this.onTap});

  @override
  Widget build(BuildContext context) {
    final icon = device.type == DeviceType.android
        ? Icons.phone_android : Icons.computer;
    return Card(
      child: ListTile(
        leading: Icon(icon, size: 32),
        title: Text(device.name),
        trailing: StatusBadge(status: device.status),
        onTap: onTap,
      ),
    );
  }
}
