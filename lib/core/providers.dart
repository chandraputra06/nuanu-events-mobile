import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:onboard_mobile/core/network/dio_client.dart';
import 'package:onboard_mobile/core/storage/token_storage.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => const SecureTokenStorage(),
);

final sessionExpiredProvider = Provider<StreamController<void>>((ref) {
  final controller = StreamController<void>.broadcast(sync: true);
  ref.onDispose(controller.close);
  return controller;
});

final dioClientProvider = Provider<DioClient>((ref) {
  final sessionExpired = ref.watch(sessionExpiredProvider);
  return DioClient(
    storage: ref.watch(tokenStorageProvider),
    onSessionExpired: () => sessionExpired.add(null),
  );
});
