import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../../core/helpers/app_decorations.dart';
import '../../../../core/widgets/buttons/app_button.dart';
import '../../data/models/analysis_download_models.dart';
import '../../data/repositories/analysis_download_repository.dart';

class AnalysisDownloadBar extends ConsumerStatefulWidget {
  const AnalysisDownloadBar({
    super.key,
    required this.enabled,
    required this.buildRequest,
  });

  final bool enabled;
  final AnalysisDownloadRequest? Function(AnalysisDownloadFormat format)
      buildRequest;

  @override
  ConsumerState<AnalysisDownloadBar> createState() =>
      _AnalysisDownloadBarState();
}

class _AnalysisDownloadBarState extends ConsumerState<AnalysisDownloadBar> {
  AnalysisDownloadFormat? _downloadingFormat;

  Future<void> _download(AnalysisDownloadFormat format) async {
    if (!widget.enabled || _downloadingFormat != null) return;

    final request = widget.buildRequest(format);
    if (request == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Apply filters before downloading.')),
      );
      return;
    }

    setState(() => _downloadingFormat = format);

    try {
      final path = await ref
          .read(analysisDownloadRepositoryProvider)
          .downloadAndOpen(request);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Downloaded ${request.fileName}')),
      );
      debugPrint('Analysis download saved to $path');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => _downloadingFormat = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isBusy = _downloadingFormat != null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg.w,
        AppSpacing.md.h,
        AppSpacing.lg.w,
        0,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(AppSpacing.lg.w),
        decoration: AppDecorations.card(colors),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Download Report', style: AppTextStyles.sectionTitle(colors)),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              'Export the current analysis using the applied filters.',
              style: AppTextStyles.caption(colors),
            ),
            SizedBox(height: AppSpacing.md.h),
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: _buttonLabel(
                      'PDF',
                      AnalysisDownloadFormat.pdf,
                    ),
                    onPressed: !widget.enabled || isBusy
                        ? null
                        : () => _download(AnalysisDownloadFormat.pdf),
                  ),
                ),
                SizedBox(width: AppSpacing.md.w),
                Expanded(
                  child: SecondaryButton(
                    label: _buttonLabel(
                      'Excel',
                      AnalysisDownloadFormat.excel,
                    ),
                    onPressed: !widget.enabled || isBusy
                        ? null
                        : () => _download(AnalysisDownloadFormat.excel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _buttonLabel(String label, AnalysisDownloadFormat format) {
    if (_downloadingFormat == format) {
      return 'Downloading...';
    }
    return label;
  }
}
