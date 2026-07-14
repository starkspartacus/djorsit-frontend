import 'package:hive_flutter/hive_flutter.dart';

import 'connectivity_service.dart';
import 'offline_store.dart';
import 'sync_engine.dart';

/// Initialisation globale du mode offline-first (Hive + connectivité + sync).
class OfflineBootstrap {
  OfflineBootstrap._();

  static bool _ready = false;
  static bool get isReady => _ready;

  static Future<void> init() async {
    if (_ready) return;
    await Hive.initFlutter();
    await OfflineStore.instance.init();
    await ConnectivityService.instance.init();
    _ready = true;

    if (await ConnectivityService.instance.checkIsOnline()) {
      await SyncEngine.instance.flush();
    }

    ConnectivityService.instance.onStatusChanged.listen((online) {
      if (online) SyncEngine.instance.flush();
    });
  }
}
