import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/domain/entity/multimedia_item.dart';
import '../../core/router/app_router.dart';

/// Thiqa Player's start screen: open a file or a link in the original player.
class ThiqaHomeScreen extends StatelessWidget {
  const ThiqaHomeScreen({super.key});

  static void play(BuildContext context, String url, String name) {
    unawaited(
      PlayerRoute(
        $extra: PlayerRouteExtra(
          item: MultimediaItem(
            title: name,
            url: url,
            posterUrl: '',
            provider: 'Local',
            episodes: [Episode(name: name, url: url, posterUrl: '')],
          ),
          videoUrl: url,
        ),
      ).push<void>(context),
    );
  }

  Future<void> _pickFile(BuildContext context) async {
    final picked = await FilePicker.pickFile(type: FileType.video);
    if (picked?.path != null && context.mounted) {
      play(context, picked!.path!, picked.name);
    }
  }

  Future<void> _openLink(BuildContext context) async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('رابط الفيديو / Video link'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://...'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          FilledButton(onPressed: () => Navigator.pop(ctx, controller.text.trim()), child: const Text('تشغيل')),
        ],
      ),
    );
    if (url != null && url.isNotEmpty && context.mounted) {
      play(context, url, Uri.tryParse(url)?.pathSegments.lastOrNull ?? url);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.play_circle_fill_rounded, size: 96, color: scheme.primary),
                const SizedBox(height: 16),
                Text('ثقة بلاير', style: Theme.of(context).textTheme.headlineMedium),
                Text('Thiqa Player', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 32),
                SizedBox(
                  width: 280,
                  child: FilledButton.icon(
                    autofocus: true,
                    onPressed: () => _pickFile(context),
                    icon: const Icon(Icons.video_file_rounded),
                    label: const Text('فتح فيديو من الجهاز'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: 280,
                  child: OutlinedButton.icon(
                    onPressed: () => _openLink(context),
                    icon: const Icon(Icons.link_rounded),
                    label: const Text('فتح رابط'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
