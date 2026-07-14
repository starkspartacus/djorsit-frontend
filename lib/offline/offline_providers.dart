import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'connectivity_service.dart';
import 'offline_store.dart';
import 'sync_engine.dart';

/// État réseau : true = en ligne.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  yield await ConnectivityService.instance.checkIsOnline();
  yield* ConnectivityService.instance.onStatusChanged;
});

/// Nombre d'actions en attente de synchronisation.
final pendingSyncCountProvider = FutureProvider<int>((ref) async {
  ref.watch(connectivityProvider);
  return OfflineStore.instance.pendingCount();
});

/// Déclenche manuellement la synchronisation.
final syncNowProvider = Provider<Future<int> Function()>((ref) {
  return () async {
    final count = await SyncEngine.instance.flush();
    ref.invalidate(pendingSyncCountProvider);
    return count;
  };
});

void registerOfflineSyncInvalidator(void Function() invalidateAll) {
  SyncEngine.instance.onSyncCompleted = invalidateAll;
}
