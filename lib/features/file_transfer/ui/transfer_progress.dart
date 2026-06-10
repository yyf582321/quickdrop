import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quickdrop/features/file_transfer/transfer_engine.dart';
import 'package:quickdrop/features/file_transfer/transfer_task.dart';

class TransferProgressPage extends ConsumerWidget {
  const TransferProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(transferEngineProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('传输进度')),
      body: tasks.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text('没有传输任务', style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: tasks.length,
              itemBuilder: (context, index) => _buildTaskTile(tasks[index]),
            ),
    );
  }

  Widget _buildTaskTile(TransferTask task) {
    final icon = task.direction == TransferDirection.send
        ? Icons.file_upload : Icons.file_download;
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(task.fileName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_formatSize(task.fileSize)),
            if (task.status == TransferStatus.transferring)
              LinearProgressIndicator(value: task.progress / 100),
            if (task.status == TransferStatus.failed)
              Text(task.error ?? '传输失败', style: const TextStyle(color: Colors.red)),
          ],
        ),
        trailing: _buildStatusIcon(task.status),
      ),
    );
  }

  Widget _buildStatusIcon(TransferStatus status) {
    return switch (status) {
      TransferStatus.completed => const Icon(Icons.check_circle, color: Colors.green),
      TransferStatus.failed => const Icon(Icons.error, color: Colors.red),
      TransferStatus.transferring => const SizedBox(
        width: 20, height: 20,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      TransferStatus.pending => const Icon(Icons.hourglass_empty),
      TransferStatus.paused => const Icon(Icons.pause_circle),
    };
  }

  String _formatSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
