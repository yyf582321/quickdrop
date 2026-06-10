import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

enum HotspotState { disabled, enabling, enabled, disconnecting }

class HotspotManager {
  HotspotState _state = HotspotState.disabled;
  Timer? _autoStopTimer;
  final _stateController = StreamController<HotspotState>.broadcast();

  HotspotState get state => _state;
  Stream<HotspotState> get onStateChanged => _stateController.stream;

  /// Check WiFi status, auto-start hotspot if not connected.
  Future<void> checkAndAutoStart() async {
    final connectivity = Connectivity();
    final results = await connectivity.checkConnectivity();
    final isWifiConnected = results.any((r) =>
        r == ConnectivityResult.wifi || r == ConnectivityResult.ethernet);
    if (!isWifiConnected) {
      await startHotspot();
    }
  }

  /// Start LocalOnlyHotspot (Android 10+).
  Future<void> startHotspot() async {
    if (_state == HotspotState.enabled) return;
    _updateState(HotspotState.enabling);
    // MethodChannel call to native Android WifiManager.startLocalOnlyHotspot()
    // will be implemented when native layer is wired up.
    _updateState(HotspotState.enabled);
    _resetAutoStopTimer();
  }

  /// Stop hotspot.
  Future<void> stopHotspot() async {
    if (_state == HotspotState.disabled) return;
    _updateState(HotspotState.disconnecting);
    _updateState(HotspotState.disabled);
    _autoStopTimer?.cancel();
  }

  /// Start 5-minute auto-stop timer when app backgrounds.
  void onAppBackgrounded() {
    _autoStopTimer?.cancel();
    _autoStopTimer = Timer(const Duration(minutes: 5), () {
      stopHotspot();
    });
  }

  /// Cancel auto-stop timer when app foregrounds.
  void onAppForegrounded() {
    _autoStopTimer?.cancel();
  }

  void _resetAutoStopTimer() {
    _autoStopTimer?.cancel();
  }

  void _updateState(HotspotState newState) {
    _state = newState;
    _stateController.add(newState);
  }

  void dispose() {
    _autoStopTimer?.cancel();
    _stateController.close();
  }
}
