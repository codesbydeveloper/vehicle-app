import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';

class LogPhotoThumbnail extends StatelessWidget {
  const LogPhotoThumbnail({
    super.key,
    required this.imageUrl,
    this.size = 56,
  });

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: SizedBox(
        width: size.w,
        height: size.w,
        child: _LocalOrNetworkImage(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          placeholder: Container(
            color: colors.grey100,
            child: Center(
              child: SizedBox(
                width: 18.w,
                height: 18.w,
                child: CircularProgressIndicator(strokeWidth: 2, color: colors.armyGreen),
              ),
            ),
          ),
          error: Container(
            color: colors.grey100,
            child: Icon(LucideIcons.imageOff, size: 20.sp, color: colors.grey400),
          ),
        ),
      ),
    );
  }
}

class LogPhotosSection extends StatelessWidget {
  const LogPhotosSection({super.key, required this.photoUrls});

  final List<String> photoUrls;

  @override
  Widget build(BuildContext context) {
    if (photoUrls.isEmpty) return const SizedBox.shrink();

    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Photos', style: AppTextStyles.label(colors)),
        SizedBox(height: AppSpacing.sm.h),
        if (photoUrls.length == 1)
          LogPhotoPreview(imageUrl: photoUrls.first)
        else
          SizedBox(
            height: 160.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photoUrls.length,
              separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm.w),
              itemBuilder: (context, index) {
                return SizedBox(
                  width: 160.w,
                  child: LogPhotoPreview(imageUrl: photoUrls[index]),
                );
              },
            ),
          ),
      ],
    );
  }
}

class LogPhotoPreview extends StatelessWidget {
  const LogPhotoPreview({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return GestureDetector(
      onTap: () => _openFullScreen(context, imageUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: AspectRatio(
          aspectRatio: 16 / 9,
          child: _LocalOrNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.cover,
            placeholder: Container(
              color: colors.grey100,
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: Container(
              color: colors.grey100,
              child: Icon(LucideIcons.imageOff, size: 32.sp, color: colors.grey400),
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreen(BuildContext context, String url) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        insetPadding: EdgeInsets.all(AppSpacing.lg.w),
        child: Stack(
          children: [
            InteractiveViewer(
              child: _LocalOrNetworkImage(
                imageUrl: url,
                fit: BoxFit.contain,
                placeholder: const Center(child: CircularProgressIndicator()),
                error: const Center(child: Icon(Icons.broken_image)),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                icon: const Icon(Icons.close),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalOrNetworkImage extends StatelessWidget {
  const _LocalOrNetworkImage({
    required this.imageUrl,
    required this.fit,
    required this.placeholder,
    required this.error,
  });

  final String imageUrl;
  final BoxFit fit;
  final Widget placeholder;
  final Widget error;

  bool get _isLocal {
    final path = imageUrl.replaceFirst('file://', '');
    return !imageUrl.startsWith('http') && File(path).existsSync();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLocal) {
      return Image.file(
        File(imageUrl.replaceFirst('file://', '')),
        fit: fit,
        errorBuilder: (_, __, ___) => error,
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl,
      fit: fit,
      placeholder: (_, __) => placeholder,
      errorWidget: (_, __, ___) => error,
    );
  }
}
