import 'dart:async';

class ClipboardSync {
  bool _autoMode = false;
  String _lastLocalText = '';

  bool get isAutoMode => _autoMode;
  String get lastLocalText => _lastLocalText;

  final _textController = StreamController<String>.broadcast(sync: true);
  Stream<String> get onNewText => _textController.stream;

  void setAutoMode(bool enabled) {
    _autoMode = enabled;
  }

  /// Updates local clipboard text. Returns true if new content was detected.
  bool updateLocalText(String text) {
    if (text == _lastLocalText) return false;
    _lastLocalText = text;
    if (_autoMode && text.isNotEmpty) {
      _textController.add(text);
    }
    return true;
  }

  /// Receives remote clipboard text.
  void receiveRemoteText(String text) {
    _lastLocalText = text;
    _textController.add(text);
  }

  void dispose() {
    _textController.close();
  }
}
