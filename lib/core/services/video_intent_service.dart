import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entity/multimedia_item.dart';
import '../router/app_router.dart';

/// Thiqa Player: opens a video another app handed us (ACTION_VIEW) in the
/// original SkyStream player, as a direct "Local" source (no plugin lookup).
class VideoIntentService {
  VideoIntentService(this._ref);
  final Ref _ref;
  static const _channel = MethodChannel('dev.thiqa.player/video_intent');
  bool _started = false;

  Future<void> start() async {
    if (_started) return;
    _started = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'newVideo') _open(Map<String, dynamic>.from(call.arguments as Map));
    });
    final initial = await _channel.invokeMapMethod<String, dynamic>('getInitialVideo');
    if (initial != null) _open(initial);
  }

  Future<void> _open(Map<String, dynamic> v) async {
    final uri = (v['uri'] as String?) ?? '';
    if (uri.isEmpty) return;
    var title = (v['title'] as String?) ?? '';
    if (title.isEmpty) title = 'Video';
    final router = _ref.read(appRouterProvider);
    // The navigator may not be mounted yet on a cold start.
    for (var i = 0; i < 50; i++) {
      final ctx = router.routerDelegate.navigatorKey.currentContext;
      if (ctx != null && ctx.mounted) {
        final item = MultimediaItem(
          title: title,
          url: uri,
          posterUrl: '',
          provider: 'Local',
          episodes: [Episode(name: title, url: uri, posterUrl: '')],
        );
        unawaited(PlayerRoute($extra: PlayerRouteExtra(item: item, videoUrl: uri)).push<void>(ctx));
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
  }
}

final videoIntentServiceProvider = Provider<VideoIntentService>((ref) => VideoIntentService(ref));
