import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quickdrop/features/pairing/pair_state.dart';
import 'package:quickdrop/shared/device_model.dart';
import 'package:quickdrop/shared/widgets/device_card.dart';
import 'package:quickdrop/shared/app_router.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final devices = ref.watch(deviceListProvider);
    return Scaffold(
      appBar: AppBar(
        title: const Text('QuickDrop'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: '刷新',
            onPressed: () {},
          ),
        ],
      ),
      body: devices.isEmpty
          ? _buildEmptyState(context)
          : _buildDeviceList(context, devices),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showActionSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('传输'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.devices, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('还没有配对设备', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            '电脑端显示二维码，手机端扫码配对',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.pushNamed(context, AppRouter.qrScanner),
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('扫描二维码'),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceList(BuildContext context, List<DeviceInfo> devices) {
    return ListView.builder(
      padding: const EdgeInsets.all(8),
      itemCount: devices.length,
      itemBuilder: (context, index) => DeviceCard(
        device: devices[index],
        onTap: () => _showDeviceMenu(context, devices[index]),
      ),
    );
  }

  void _showActionSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.qr_code_scanner),
              title: const Text('扫码配对'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, AppRouter.qrScanner);
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code),
              title: const Text('显示二维码（电脑端）'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, AppRouter.qrCode);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showDeviceMenu(BuildContext context, DeviceInfo device) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.file_upload),
              title: const Text('发送文件'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, AppRouter.filePick);
              },
            ),
            ListTile(
              leading: const Icon(Icons.content_paste),
              title: const Text('发送剪贴板'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, AppRouter.clipboard);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link),
              title: const Text('发送链接'),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, AppRouter.linkSettings);
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: Colors.red),
              title: const Text('解绑设备', style: TextStyle(color: Colors.red)),
              onTap: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }
}
