import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'transfer_task.dart';

class TransferEngine extends StateNotifier<List<TransferTask>> {
  TransferEngine() : super([]);

  List<TransferTask> get tasks => state;

  void addTask({
    required String id,
    required String deviceId,
    required String fileName,
    required int fileSize,
    required TransferDirection direction,
  }) {
    state = [
      ...state,
      TransferTask(
        id: id,
        deviceId: deviceId,
        fileName: fileName,
        fileSize: fileSize,
        direction: direction,
      ),
    ];
  }

  void updateProgress(String taskId, double progress) {
    state = state.map((t) {
      if (t.id == taskId) {
        return t.copyWith(
          progress: progress,
          status: TransferStatus.transferring,
        );
      }
      return t;
    }).toList();
  }

  void completeTask(String taskId) {
    state = state.map((t) {
      if (t.id == taskId) {
        return t.copyWith(progress: 100, status: TransferStatus.completed);
      }
      return t;
    }).toList();
  }

  void failTask(String taskId, String error) {
    state = state.map((t) {
      if (t.id == taskId) {
        return t.copyWith(status: TransferStatus.failed, error: error);
      }
      return t;
    }).toList();
  }

  void removeTask(String taskId) {
    state = state.where((t) => t.id != taskId).toList();
  }

  void clearCompleted() {
    state = state.where((t) => t.status != TransferStatus.completed).toList();
  }
}

final transferEngineProvider = StateNotifierProvider<TransferEngine, List<TransferTask>>((ref) {
  return TransferEngine();
});
