import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../upload/upload.dart';
import 'neo_container.dart';

/// Élément média affiché dans la grille (local ou uploadé).
class _MediaTile {
  _MediaTile.uploaded(this.url, this.file)
      : progress = 1,
        uploading = false;

  _MediaTile.uploading(this.file, this.progress)
      : url = null,
        uploading = true;

  final LocalMediaFile? file;
  final String? url;
  final double progress;
  final bool uploading;
}

/// Carte réutilisable : sélection + upload UploadThing + aperçu.
class MediaUploadCard extends ConsumerStatefulWidget {
  const MediaUploadCard({
    super.key,
    required this.route,
    required this.onUrlsChanged,
    this.title = 'Ajouter des médias',
    this.subtitle,
    this.maxImages = 5,
    this.maxVideos = 2,
    this.initialUrls = const [],
  });

  final UploadRoute route;
  final ValueChanged<List<String>> onUrlsChanged;
  final String title;
  final String? subtitle;
  final int maxImages;
  final int maxVideos;
  final List<String> initialUrls;

  @override
  ConsumerState<MediaUploadCard> createState() => _MediaUploadCardState();
}

class _MediaUploadCardState extends ConsumerState<MediaUploadCard> {
  final _picker = ImagePicker();
  final List<_MediaTile> _tiles = [];
  bool _busy = false;

  int get _imageCount =>
      _tiles.where((t) => t.url != null && !(t.file?.isVideo ?? false)).length +
      _tiles.where((t) => t.uploading && !(t.file?.isVideo ?? false)).length;

  int get _videoCount =>
      _tiles.where((t) => t.url != null && (t.file?.isVideo ?? false)).length +
      _tiles.where((t) => t.uploading && (t.file?.isVideo ?? false)).length;

  @override
  void initState() {
    super.initState();
    for (final url in widget.initialUrls) {
      _tiles.add(_MediaTile.uploaded(url, null));
    }
  }

  void _emitUrls() {
    final urls = _tiles
        .map((t) => t.url)
        .whereType<String>()
        .where((u) => u.isNotEmpty)
        .toList();
    widget.onUrlsChanged(urls);
  }

  Future<void> _pick(ImageSource source, {required bool video}) async {
    if (_busy) return;

    if (video && _videoCount >= widget.maxVideos) {
      _toast('Maximum ${widget.maxVideos} vidéo(s).');
      return;
    }
    if (!video && _imageCount >= widget.maxImages) {
      _toast('Maximum ${widget.maxImages} photo(s).');
      return;
    }

    final xFile = video
        ? await _picker.pickVideo(source: source, maxDuration: const Duration(minutes: 2))
        : await _picker.pickImage(source: source, imageQuality: 85);

    if (xFile == null || !mounted) return;

    setState(() => _busy = true);
    try {
      final client = ref.read(uploadThingClientProvider);
      final local = await client.fromXFile(xFile);

      if (local.isVideo && _videoCount >= widget.maxVideos) {
        _toast('Maximum ${widget.maxVideos} vidéo(s).');
        return;
      }
      if (!local.isVideo && _imageCount >= widget.maxImages) {
        _toast('Maximum ${widget.maxImages} photo(s).');
        return;
      }

      final index = _tiles.length;
      setState(() {
        _tiles.add(_MediaTile.uploading(local, 0));
      });

      final results = await client.uploadFiles(
        route: widget.route,
        files: [local],
        onFileProgress: (_, p) {
          if (!mounted) return;
          setState(() {
            _tiles[index] = _MediaTile.uploading(local, p);
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _tiles[index] = _MediaTile.uploaded(results.first.url, local);
      });
      _emitUrls();
    } on UploadException catch (e) {
      if (mounted) {
        setState(() {
          if (_tiles.isNotEmpty && _tiles.last.uploading) {
            _tiles.removeLast();
          }
        });
        _toast(e.message);
      }
    } catch (_) {
      if (mounted) _toast('Upload impossible. Réessayez.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showSourceSheet({required bool video}) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Symbols.photo_camera),
              title: Text(video ? 'Filmer' : 'Prendre une photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.camera, video: video);
              },
            ),
            ListTile(
              leading: const Icon(Symbols.photo_library),
              title: const Text('Choisir depuis la galerie'),
              onTap: () {
                Navigator.pop(ctx);
                _pick(ImageSource.gallery, video: video);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _removeAt(int index) {
    setState(() => _tiles.removeAt(index));
    _emitUrls();
  }

  @override
  Widget build(BuildContext context) {
    final canAddImage = _imageCount < widget.maxImages && !_busy;
    final canAddVideo = _videoCount < widget.maxVideos && !_busy;

    return NeoContainer(
      radius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onSurface,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (widget.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.subtitle!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (_tiles.isNotEmpty)
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (var i = 0; i < _tiles.length; i++)
                  _Thumb(
                    tile: _tiles[i],
                    onRemove: _busy ? null : () => _removeAt(i),
                  ),
              ],
            ),
          if (_tiles.isNotEmpty) const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ActionChip(
                  icon: Symbols.add_a_photo,
                  label: _busy ? 'Envoi...' : 'Photo',
                  enabled: canAddImage,
                  onTap: () => _showSourceSheet(video: false),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ActionChip(
                  icon: Symbols.videocam,
                  label: _busy ? 'Envoi...' : 'Vidéo',
                  enabled: canAddVideo,
                  onTap: () => _showSourceSheet(video: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '$_imageCount/${widget.maxImages} photos · $_videoCount/${widget.maxVideos} vidéos',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: AnimatedOpacity(
        opacity: enabled ? 1 : 0.45,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          decoration: Neo.raised(radius: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Thumb extends StatelessWidget {
  const _Thumb({required this.tile, this.onRemove});

  final _MediaTile tile;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final isVideo = tile.file?.isVideo ?? tile.url?.contains('.mp4') == true;

    Widget preview;
    if (tile.file != null && File(tile.file!.path).existsSync()) {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: isVideo
            ? Container(
                color: AppColors.surfaceContainerHigh,
                alignment: Alignment.center,
                child: const Icon(Symbols.play_circle, color: AppColors.primary, size: 36),
              )
            : Image.file(
                File(tile.file!.path),
                width: 88,
                height: 88,
                fit: BoxFit.cover,
              ),
      );
    } else {
      preview = Container(
        width: 88,
        height: 88,
        decoration: Neo.pressed(radius: 12),
        alignment: Alignment.center,
        child: Icon(
          isVideo ? Symbols.videocam : Symbols.image,
          color: AppColors.primary,
        ),
      );
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        SizedBox(width: 88, height: 88, child: preview),
        if (tile.uploading)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  value: tile.progress > 0 ? tile.progress : null,
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        if (onRemove != null && !tile.uploading)
          Positioned(
            top: -6,
            right: -6,
            child: GestureDetector(
              onTap: onRemove,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: AppColors.error,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Symbols.close, size: 14, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }
}
