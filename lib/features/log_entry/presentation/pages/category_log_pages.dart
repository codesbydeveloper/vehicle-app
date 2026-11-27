import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/app_colors.dart';
import '../../../../core/config/app_radius.dart';
import '../../../../core/config/app_spacing.dart';
import '../../../../core/config/app_text_styles.dart';
import '../../../auth/presentation/providers/user_permissions_provider.dart';
import '../../data/repositories/issue_voucher_repository.dart';
import '../models/log_category.dart';
import '../providers/category_log_providers.dart';
import '../utils/log_navigation_helpers.dart';
import '../widgets/equipment_search_widgets.dart';
import '../widgets/log_list_scaffold.dart';
import '../widgets/log_photo_widgets.dart';

class CategoryLogListPage extends ConsumerWidget {
  const CategoryLogListPage({super.key, required this.category});

  final LogCategory category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final logsAsync = ref.watch(categoryLogsListProvider(category));
    final canManageData = ref.watch(canManageDataProvider);

    return LogListScaffold(
      title: category.listTitle,
      onAdd: canManageData ? () => context.push(category.addRoute) : null,
      child: RefreshIndicator(
        onRefresh: () async =>
            ref.invalidate(categoryLogsListProvider(category)),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: EquipmentSearchPanel(
                category: category,
                showAddVisitButton: canManageData,
                onVisitSelected: (visit) =>
                    context.push(category.detailRoute(visit.logId)),
              ),
            ),
            ...logsAsync.when(
              loading: () => const [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (error, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.lg.w),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(error.toString(), textAlign: TextAlign.center),
                          SizedBox(height: AppSpacing.md.h),
                          FilledButton(
                            onPressed: () => ref.invalidate(
                              categoryLogsListProvider(category),
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              data: (logs) {
                if (logs.isEmpty) {
                  return [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.all(AppSpacing.lg.w),
                          child: Text(
                            canManageData
                                ? 'No logs added yet.\nTap Add Log to create one.'
                                : 'No logs available.',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.bodyMedium(colors),
                          ),
                        ),
                      ),
                    ),
                  ];
                }

                return [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      AppSpacing.lg.w,
                      AppSpacing.lg.h,
                      AppSpacing.lg.w,
                      96.h,
                    ),
                    sliver: SliverList.separated(
                      itemCount: logs.length,
                      separatorBuilder: (_, __) =>
                          SizedBox(height: AppSpacing.sm.h),
                      itemBuilder: (context, index) {
                        final log = logs[index];
                        return Material(
                          color: colors.cardColor,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            onTap: () =>
                                context.push(category.detailRoute(log.id)),
                            child: Container(
                              padding: EdgeInsets.all(AppSpacing.lg.w),
                              decoration: BoxDecoration(
                                borderRadius:
                                    BorderRadius.circular(AppRadius.md),
                                border: Border.all(color: colors.border),
                              ),
                              child: Row(
                                children: [
                                  if (log.photoUrl != null) ...[
                                    LogPhotoThumbnail(imageUrl: log.photoUrl!),
                                    SizedBox(width: AppSpacing.md.w),
                                  ],
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          log.title,
                                          style:
                                              AppTextStyles.bodyMedium(colors),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          log.subtitle,
                                          style: AppTextStyles.caption(colors),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    Icons.chevron_right,
                                    color: colors.grey400,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ];
              },
            ),
          ],
        ),
      ),
    );
  }
}

class CategoryLogDetailPage extends ConsumerStatefulWidget {
  const CategoryLogDetailPage({
    super.key,
    required this.category,
    required this.logId,
  });

  final LogCategory category;
  final int logId;

  @override
  ConsumerState<CategoryLogDetailPage> createState() => _CategoryLogDetailPageState();
}

class _CategoryLogDetailPageState extends ConsumerState<CategoryLogDetailPage> {
  var _isDeleting = false;
  var _isDownloadingVoucher = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final args = CategoryLogDetailArgs(category: widget.category, id: widget.logId);
    final detailAsync = ref.watch(categoryLogDetailProvider(args));
    final canManageData = ref.watch(canManageDataProvider);

    return LogDetailScaffold(
      title: '${widget.category.label} Log Details',
      isDeleting: _isDeleting,
      canManageData: canManageData,
      onUpdate: canManageData
          ? () => context.push(widget.category.editRoute(widget.logId))
          : null,
      onDelete: canManageData ? () => _confirmDelete(context) : null,
      child: detailAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.lg.w),
            child: Text(error.toString(), textAlign: TextAlign.center),
          ),
        ),
        data: (detail) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg.w,
            AppSpacing.lg.h,
            AppSpacing.lg.w,
            AppSpacing.lg.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (detail.photoUrls.isNotEmpty) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(AppSpacing.lg.w),
                  decoration: BoxDecoration(
                    color: colors.cardColor,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: colors.border),
                  ),
                  child: LogPhotosSection(photoUrls: detail.photoUrls),
                ),
                SizedBox(height: AppSpacing.md.h),
              ],
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(AppSpacing.lg.w),
                decoration: BoxDecoration(
                  color: colors.cardColor,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: colors.border),
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < detail.fields.length; i++) ...[
                      LogDetailFieldRow(
                        label: detail.fields[i].label,
                        value: detail.fields[i].value,
                      ),
                      if (i < detail.fields.length - 1)
                        Divider(height: 1, color: colors.border),
                    ],
                  ],
                ),
              ),
              if (detail.issueVoucherPath != null) ...[
                SizedBox(height: AppSpacing.md.h),
                _IssueVoucherDownloadButton(
                  isDownloading: _isDownloadingVoucher,
                  onPressed: () => _downloadIssueVoucher(detail),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _downloadIssueVoucher(LogDetailData detail) async {
    final path = detail.issueVoucherPath;
    if (path == null || _isDownloadingVoucher) return;

    setState(() => _isDownloadingVoucher = true);
    try {
      final filePath = await ref.read(issueVoucherRepositoryProvider).downloadAndOpen(
            path: path,
            fileName: detail.issueVoucherFileName ?? 'issue-voucher.pdf',
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Downloaded ${_fileNameFromPath(filePath)}')),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) setState(() => _isDownloadingVoucher = false);
    }
  }

  String _fileNameFromPath(String path) {
    return path.split(RegExp(r'[\\/]')).last;
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Log'),
        content: const Text('Are you sure you want to delete this log entry?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    try {
      await deleteCategoryLog(ref, widget.category, widget.logId);
      ref.invalidate(categoryLogsListProvider(widget.category));
      invalidateLocalDerivedData(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Log deleted successfully')),
      );
      context.go(widget.category.listRoute);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _isDeleting = false);
    }
  }
}

class _IssueVoucherDownloadButton extends StatelessWidget {
  const _IssueVoucherDownloadButton({
    required this.isDownloading,
    required this.onPressed,
  });

  final bool isDownloading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(AppSpacing.lg.w),
      decoration: BoxDecoration(
        color: colors.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Issue Voucher',
              style: AppTextStyles.caption(colors),
            ),
          ),
          FilledButton.icon(
            onPressed: isDownloading ? null : onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: colors.armyGreen,
              minimumSize: Size(132.w, 42.h),
            ),
            icon: Icon(
              Icons.file_download_outlined,
              size: 18.sp,
            ),
            label: Text(isDownloading ? 'Downloading...' : 'Download'),
          ),
        ],
      ),
    );
  }
}
