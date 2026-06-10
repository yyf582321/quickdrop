import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';

class FilePickPage extends StatelessWidget {
  const FilePickPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('选择文件')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.file_upload_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text('选择要发送的文件', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('支持任意文件类型', style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => _pickFiles(context),
              icon: const Icon(Icons.folder_open),
              label: const Text('浏览文件'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickFiles(BuildContext context) async {
    final result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );
    if (result != null && context.mounted) {
      final files = result.files;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('已选择 ${files.length} 个文件')),
      );
      Navigator.pushNamed(context, '/transfers');
    }
  }
}
