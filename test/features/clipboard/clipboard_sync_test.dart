import 'package:flutter_test/flutter_test.dart';
import 'package:quickdrop/features/clipboard/clipboard_sync.dart';

void main() {
  group('ClipboardSync', () {
    test('should start with manual mode', () {
      final sync = ClipboardSync();
      expect(sync.isAutoMode, false);
    });

    test('should toggle auto mode', () {
      final sync = ClipboardSync();
      sync.setAutoMode(true);
      expect(sync.isAutoMode, true);
      sync.setAutoMode(false);
      expect(sync.isAutoMode, false);
    });

    test('should buffer clipboard text', () {
      final sync = ClipboardSync();
      sync.updateLocalText('hello');
      expect(sync.lastLocalText, 'hello');
    });

    test('should not resend same text', () {
      final sync = ClipboardSync();
      sync.updateLocalText('hello');
      final result = sync.updateLocalText('hello');
      expect(result, false);
    });

    test('should emit text on stream in auto mode', () {
      final sync = ClipboardSync();
      sync.setAutoMode(true);
      String? received;
      sync.onNewText.listen((t) => received = t);
      sync.updateLocalText('auto-sync');
      expect(received, 'auto-sync');
    });
  });
}
