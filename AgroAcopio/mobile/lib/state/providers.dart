import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/agro_repository.dart';
import '../data/api_service.dart';
import '../data/local_cache.dart';
import 'session_controller.dart';
import 'session_state.dart';

final apiProvider = Provider<ApiService>((ref) => ApiService());

final cacheProvider = Provider<LocalCache>((ref) => LocalCache());

final repositoryProvider = Provider<AgroRepository>((ref) {
  return AgroRepository(
    api: ref.watch(apiProvider),
    cache: ref.watch(cacheProvider),
  );
});

final sessionProvider = NotifierProvider<SessionController, SessionState>(
  SessionController.new,
);
