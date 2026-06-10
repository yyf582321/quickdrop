import 'dart:async';

class LinkHandler {
  final _linkController = StreamController<String>.broadcast();
  Stream<String> get onLinkReceived => _linkController.stream;

  void receiveLink(String url) {
    if (!_isValidUrl(url)) {
      throw FormatException('Invalid URL: $url');
    }
    _linkController.add(url);
  }

  bool _isValidUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  }

  void dispose() {
    _linkController.close();
  }
}
