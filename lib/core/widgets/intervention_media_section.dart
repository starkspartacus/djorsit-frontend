import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import 'media_upload_card.dart';
import 'media_viewer.dart';
import 'neo_container.dart';

/// Galerie + upload de médias d'intervention (avant/après).
class InterventionMediaSection extends StatelessWidget {
  const InterventionMediaSection({
    super.key,
    required this.mediaUrls,
    required this.onMediaAdded,
    this.readOnly = false,
    this.loading = false,
  });

  final List<String> mediaUrls;
  final ValueChanged<List<String>> onMediaAdded;
  final bool readOnly;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (mediaUrls.isNotEmpty) ...[
          NeoContainer(
            radius: 20,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Photos & vidéos',
                        style: TextStyle(
                          color: AppColors.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (readOnly && mediaUrls.isNotEmpty)
                      TextButton.icon(
                        onPressed: () => MediaViewer.open(
                          context,
                          urls: mediaUrls,
                        ),
                        icon: const Icon(Symbols.fullscreen, size: 18),
                        label: const Text('Agrandir'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (var i = 0; i < mediaUrls.length; i++)
                      _RemoteThumb(
                        url: mediaUrls[i],
                        allUrls: mediaUrls,
                        index: i,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (!readOnly)
          MediaUploadCard(
            route: UploadRoute.interventionMedia,
            title: 'Ajouter des médias',
            subtitle:
                'Photos ou vidéos avant/après l’intervention (visible par le client).',
            maxImages: 8,
            maxVideos: 2,
            initialUrls: const [],
            onUrlsChanged: loading ? (_) {} : onMediaAdded,
          ),
      ],
    );
  }
}

class _RemoteThumb extends StatelessWidget {
  const _RemoteThumb({
    required this.url,
    required this.allUrls,
    required this.index,
  });

  final String url;
  final List<String> allUrls;
  final int index;

  bool get _isVideo => MediaViewer.isVideoUrl(url);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => MediaViewer.open(context, urls: allUrls, initialIndex: index),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _isVideo
                ? Container(
                    width: 88,
                    height: 88,
                    color: AppColors.surfaceContainerHigh,
                    alignment: Alignment.center,
                    child: const Icon(
                      Symbols.play_circle,
                      color: AppColors.primary,
                      size: 36,
                    ),
                  )
                : Image.network(
                    url,
                    width: 88,
                    height: 88,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 88,
                      height: 88,
                      color: AppColors.surfaceContainerHigh,
                      alignment: Alignment.center,
                      child: const Icon(Symbols.broken_image),
                    ),
                  ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.circular(6),
              ),
              alignment: Alignment.center,
              child: Icon(
                _isVideo ? Symbols.videocam : Symbols.zoom_in,
                size: 14,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
