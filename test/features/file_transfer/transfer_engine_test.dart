import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/features/file_transfer/transfer_engine.dart';
import 'package:quickdrop/features/file_transfer/transfer_task.dart';

void main() {
  group('TransferEngine', () {
    test('should create and track transfer tasks', () {
      final engine = TransferEngine();
      engine.addTask(
        id: 'task1',
        deviceId: 'dev1',
        fileName: 'test.jpg',
        fileSize: 1024,
        direction: TransferDirection.send,
      );
      expect(engine.tasks.length, 1);
      expect(engine.tasks.first.status, TransferStatus.pending);
    });

    test('should update transfer progress', () {
      final engine = TransferEngine();
      engine.addTask(
        id: 'task1', deviceId: 'dev1',
        fileName: 'test.jpg', fileSize: 1024,
        direction: TransferDirection.send,
      );
      engine.updateProgress('task1', 50.0);
      expect(engine.tasks.first.progress, 50.0);
      expect(engine.tasks.first.status, TransferStatus.transferring);
    });

    test('should mark task as completed', () {
      final engine = TransferEngine();
      engine.addTask(
        id: 'task1', deviceId: 'dev1',
        fileName: 'test.jpg', fileSize: 1024,
        direction: TransferDirection.send,
      );
      engine.completeTask('task1');
      expect(engine.tasks.first.status, TransferStatus.completed);
      expect(engine.tasks.first.progress, 100.0);
    });

    test('should mark task as failed with error', () {
      final engine = TransferEngine();
      engine.addTask(
        id: 'task1', deviceId: 'dev1',
        fileName: 'test.jpg', fileSize: 1024,
        direction: TransferDirection.send,
      );
      engine.failTask('task1', 'Connection lost');
      expect(engine.tasks.first.status, TransferStatus.failed);
      expect(engine.tasks.first.error, 'Connection lost');
    });

    test('should remove task by id', () {
      final engine = TransferEngine();
      engine.addTask(
        id: 'task1', deviceId: 'dev1',
        fileName: 'a.jpg', fileSize: 100,
        direction: TransferDirection.send,
      );
      engine.addTask(
        id: 'task2', deviceId: 'dev1',
        fileName: 'b.jpg', fileSize: 200,
        direction: TransferDirection.receive,
      );
      engine.removeTask('task1');
      expect(engine.tasks.length, 1);
      expect(engine.tasks.first.id, 'task2');
    });

    test('should clear completed tasks', () {
      final engine = TransferEngine();
      engine.addTask(id: 't1', deviceId: 'd1', fileName: 'a.txt', fileSize: 10, direction: TransferDirection.send);
      engine.addTask(id: 't2', deviceId: 'd1', fileName: 'b.txt', fileSize: 20, direction: TransferDirection.send);
      engine.completeTask('t1');
      engine.clearCompleted();
      expect(engine.tasks.length, 1);
      expect(engine.tasks.first.id, 't2');
    });
  });
}
