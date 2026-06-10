import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

class TcpConnection {
  Socket? _socket;
  ServerSocket? _serverSocket;
  final int port;
  final String? host;
  bool _isConnected = false;
  final _dataStream = StreamController<Uint8List>.broadcast();
  StreamSubscription<Uint8List>? _dataSubscription;

  Stream<Uint8List> get onData => _dataStream.stream;
  bool get isConnected => _isConnected;

  TcpConnection({this.host, this.port = 9876});

  Future<void> connect() async {
    if (host == null) throw Exception('Host is required');
    _socket = await Socket.connect(host!, port,
        timeout: const Duration(seconds: 10));
    _isConnected = true;
    _dataSubscription = _socket!.listen(
      (data) {
        if (!_dataStream.isClosed) _dataStream.add(data);
      },
      onDone: () {
        _isConnected = false;
      },
      onError: (error) {
        _isConnected = false;
        if (!_dataStream.isClosed) _dataStream.addError(error);
      },
    );
  }

  Future<void> startServer() async {
    _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
    _serverSocket!.listen((socket) {
      // Accept only first client, ignore others for simplicity
      if (_socket != null) {
        socket.close();
        return;
      }
      _socket = socket;
      _isConnected = true;
      _dataSubscription = socket.listen(
        (data) {
          if (!_dataStream.isClosed) _dataStream.add(data);
        },
        onDone: () {
          _isConnected = false;
        },
        onError: (error) {
          _isConnected = false;
          if (!_dataStream.isClosed) _dataStream.addError(error);
        },
      );
    });
  }

  Future<void> send(Uint8List data) async {
    if (_socket == null || !_isConnected) {
      throw Exception('Not connected');
    }
    _socket!.add(data);
    await _socket!.flush();
  }

  Future<void> disconnect() async {
    _isConnected = false;
    await _dataSubscription?.cancel();
    _dataSubscription = null;
    try {
      await _socket?.close();
    } catch (_) {}
    _socket = null;
    try {
      await _serverSocket?.close();
    } catch (_) {}
    _serverSocket = null;
  }

  void dispose() {
    disconnect();
    _dataStream.close();
  }
}
