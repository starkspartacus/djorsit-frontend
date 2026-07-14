import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../api/api.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/neo.dart';
import '../../upload/upload.dart';

/// Avatar circulaire avec upload UploadThing (`userAvatar`).
class AvatarPicker extends ConsumerStatefulWidget {
  const AvatarPicker({
    super.key,
    this.avatarUrl,
    this.size = 96,
    this.onUploaded,
  });

  final String? avatarUrl;
  final double size;
  final ValueChanged<String>? onUploaded;

  @override
  ConsumerState<AvatarPicker> createState() => _AvatarPickerState();
}

class _AvatarPickerState extends ConsumerState<AvatarPicker> {
  final _picker = ImagePicker();
  bool _uploading = false;
  String? _localUrl;

  String? get _displayUrl => _localUrl ?? widget.avatarUrl;

  Future<void> _pickAndUpload() async {
    if (_uploading) return;

    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
    );
    if (xFile == null || !mounted) return;

    setState(() => _uploading = true);
    try {
      final client = ref.read(uploadThingClientProvider);
      final local = await client.fromXFile(xFile);
      final results = await client.uploadFiles(
        route: UploadRoute.userAvatar,
        files: [local],
      );
      final url = results.first.url;
      if (!mounted) return;
      setState(() => _localUrl = url);
      widget.onUploaded?.call(url);
    } on UploadException catch (e) {
      if (mounted) _toast(e.message);
    } catch (_) {
      if (mounted) _toast('Impossible de mettre à jour la photo.');
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.size;

    return GestureDetector(
      onTap: _uploading ? null : _pickAndUpload,
      child: Stack(
        children: [
          Container(
            width: size,
            height: size,
            decoration: Neo.pressed(radius: size / 2).copyWith(
              gradient: _displayUrl == null
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.primaryContainer, AppColors.tertiary],
                    )
                  : null,
              image: _displayUrl != null
                  ? DecorationImage(
                      image: NetworkImage(_displayUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            alignment: Alignment.center,
            child: _displayUrl == null
                ? Icon(
                    Symbols.person,
                    color: Colors.white,
                    size: size * 0.54,
                    fill: 1,
                  )
                : null,
          ),
          if (_uploading)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black38,
                  borderRadius: BorderRadius.circular(size / 2),
                ),
                alignment: Alignment.center,
                child: const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 0,
            right: 0,
            child: Container(
              width: 32,
              height: 32,
              decoration: Neo.raised(radius: 16),
              alignment: Alignment.center,
              child: Icon(
                _uploading ? Symbols.hourglass_top : Symbols.edit,
                size: 16,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
