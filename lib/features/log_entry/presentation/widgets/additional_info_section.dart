import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/cards/section_card.dart';
import '../../../../core/widgets/textfields/app_text_field.dart';
import '../../../../core/widgets/textfields/form_fields.dart';
import '../../../shared/data/dummy_data.dart';

class AdditionalInfoSection extends StatefulWidget {
  const AdditionalInfoSection({
    super.key,
    this.missionReliabilityOptions = DummyData.missionReliabilityOptions,
    required this.equipmentStatusOptions,
    this.equipmentStatusLabel = 'Equipment Status',
    this.equipmentStatusHint = 'Select Status',
    this.showMissionReliability = true,
    this.missionReliabilityValue,
    this.equipmentStatusValue,
    this.onMissionReliabilityChanged,
    this.onEquipmentStatusChanged,
    this.onPhotoTap,
    this.photoHint = 'Upload photos of vehicle or documents',
    this.photoSelectedText,
    this.onPhotoSelected,
    this.issueVoucherSelectedText,
    this.onIssueVoucherSelected,
    this.notesController,
  });

  final List<String> missionReliabilityOptions;
  final List<String> equipmentStatusOptions;
  final String equipmentStatusLabel;
  final String equipmentStatusHint;
  final bool showMissionReliability;
  final String? missionReliabilityValue;
  final String? equipmentStatusValue;
  final ValueChanged<String?>? onMissionReliabilityChanged;
  final ValueChanged<String?>? onEquipmentStatusChanged;
  final VoidCallback? onPhotoTap;
  final String photoHint;
  final String? photoSelectedText;
  final ValueChanged<PlatformFile?>? onPhotoSelected;
  final String? issueVoucherSelectedText;
  final ValueChanged<PlatformFile?>? onIssueVoucherSelected;
  final TextEditingController? notesController;

  @override
  State<AdditionalInfoSection> createState() => _AdditionalInfoSectionState();
}

class _AdditionalInfoSectionState extends State<AdditionalInfoSection> {
  String? _localPhotoName;
  String? _localIssueVoucherName;

  Future<void> _handlePhotoTap() async {
    if (widget.onPhotoTap != null) {
      widget.onPhotoTap!.call();
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      final file = result.files.single;
      setState(() => _localPhotoName = file.name);
      widget.onPhotoSelected?.call(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Photo picker is unavailable. Stop the app and run it again.',
          ),
        ),
      );
    }
  }

  Future<void> _handleIssueVoucherTap() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ['pdf'],
        allowMultiple: false,
      );
      if (!mounted || result == null || result.files.isEmpty) return;
      final file = result.files.single;
      setState(() => _localIssueVoucherName = file.name);
      widget.onIssueVoucherSelected?.call(file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Issue voucher picker is unavailable. Stop the app and run it again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: 'Additional Information',
      children: [
        if (widget.showMissionReliability)
          SingleField(
            child: DropdownField(
              label: 'Mission Reliability',
              hint: 'Select Mission Reliability',
              isRequired: true,
              items: widget.missionReliabilityOptions,
              value: widget.missionReliabilityValue,
              onChanged: widget.onMissionReliabilityChanged,
            ),
          ),
        SingleField(
          child: DropdownField(
            label: widget.equipmentStatusLabel,
            hint: widget.equipmentStatusHint,
            isRequired: true,
            items: widget.equipmentStatusOptions,
            value: widget.equipmentStatusValue,
            onChanged: widget.onEquipmentStatusChanged,
          ),
        ),
        SingleField(
          child: UploadField(
            label: 'Attach Photos (Optional)',
            hint: widget.photoHint,
            selectedText: widget.photoSelectedText ?? _localPhotoName,
            onTap: _handlePhotoTap,
          ),
        ),
        if (widget.onIssueVoucherSelected != null)
          SingleField(
            child: UploadField(
              label: 'Issue Voucher',
              hint: 'Upload issue voucher PDF',
              selectedText:
                  widget.issueVoucherSelectedText ?? _localIssueVoucherName,
              onTap: _handleIssueVoucherTap,
            ),
          ),
        AppTextArea(
          controller: widget.notesController,
          label: 'Notes/Remarks',
          hint: 'Enter notes or any additional information...',
        ),
      ],
    );
  }
}
