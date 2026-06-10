import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

class SecureConnection {
  Socket? _socket;
  ServerSocket? _serverSocket;
  final int port;
  final String? host;
  bool _isConnected = false;
  final _dataStream = StreamController<Uint8List>.broadcast();
  StreamSubscription? _dataSubscription;

  Stream<Uint8List> get onData => _dataStream.stream;
  bool get isConnected => _isConnected;

  SecureConnection({this.host, this.port = 9876});

  Future<void> connect() async {
    if (host == null) throw Exception('Host is required');
    _socket = await Socket.connect(host!, port);
    _isConnected = true;
    _dataSubscription = _socket!.listen(
      (data) => _dataStream.add(data),
      onDone: () {
        _isConnected = false;
      },
      onError: (error) {
        _isConnected = false;
        _dataStream.addError(error);
      },
    );
  }

  Future<void> startServer() async {
    _serverSocket = await ServerSocket.bind(InternetAddress.anyIPv4, port);
    _serverSocket!.listen((socket) {
      _socket = socket;
      _isConnected = true;
      _dataSubscription = socket.listen(
        (data) => _dataStream.add(data),
        onDone: () {
          _isConnected = false;
        },
        onError: (error) {
          _isConnected = false;
          _dataStream.addError(error);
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
    await _dataSubscription?.cancel();
    await _socket?.close();
    await _serverSocket?.close();
    _socket = null;
    _serverSocket = null;
    _isConnected = false;
  }

  void dispose() {
    _dataStream.close();
  }
}
