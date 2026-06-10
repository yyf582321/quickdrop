import 'package:flutter/material.dart';

class ClipboardPage extends StatefulWidget {
  const ClipboardPage({super.key});

  @override
  State<ClipboardPage> createState() => _ClipboardPageState();
}

class _ClipboardPageState extends State<ClipboardPage> {
  bool _autoSync = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('剪贴板同步')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('自动同步'),
            subtitle: const Text('剪贴板变化时自动推送至配对设备'),
            value: _autoSync,
            onChanged: (v) => setState(() => _autoSync = v),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.content_copy),
            title: const Text('手动发送剪贴板'),
            subtitle: const Text('将当前剪贴板内容发送到已连接设备'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('剪贴板已发送')),
              );
            },
          ),
        ],
      ),
    );
  }
}
