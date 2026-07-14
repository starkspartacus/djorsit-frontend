import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

/// Détection réseau et diffusion de l'état online/offline.
class ConnectivityService {
  ConnectivityService._();

  static final ConnectivityService instance = ConnectivityService._();

  final Connectivity _connectivity = Connectivity();
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  bool _online = true;
  StreamSubscription<List<ConnectivityResult>>? _sub;

  bool get isOnline => _online;
  Stream<bool> get onStatusChanged => _controller.stream;

  Future<void> init() async {
    _online = await _checkOnline();
    _sub = _connectivity.onConnectivityChanged.listen((results) async {
      final next = _resultsOnline(results);
      if (next != _online) {
        _online = next;
        _controller.add(_online);
        if (kDebugMode) {
          debugPrint('[Offline] Connexion: ${_online ? 'online' : 'offline'}');
        }
      }
    });
  }

  Future<bool> checkIsOnline() async {
    _online = await _checkOnline();
    return _online;
  }

  Future<bool> _checkOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _resultsOnline(results);
  }

  bool _resultsOnline(List<ConnectivityResult> results) {
    return results.any(
      (r) =>
          r == ConnectivityResult.mobile ||
          r == ConnectivityResult.wifi ||
          r == ConnectivityResult.ethernet ||
          r == ConnectivityResult.vpn,
    );
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    await _controller.close();
  }
}
