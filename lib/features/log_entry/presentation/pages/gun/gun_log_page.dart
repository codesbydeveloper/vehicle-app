import 'package:file_picker/file_picker.dart' show PlatformFile;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/cards/section_card.dart';
import '../../../../../core/widgets/textfields/app_text_field.dart';
import '../../../../../core/widgets/textfields/form_fields.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../data/models/equipment_search_models.dart';
import '../../../data/models/gun_log_models.dart';
import '../../../data/repositories/gun_log_repository.dart';
import '../../models/log_category.dart';
import '../../providers/gun_log_controller.dart';
import '../../utils/equipment_search_helpers.dart';
import '../../utils/log_form_helpers.dart';
import '../../utils/log_navigation_helpers.dart';
import '../../widgets/additional_info_section.dart';
import '../../widgets/log_entry_scaffold.dart';

class GunLogPage extends ConsumerStatefulWidget {
  const GunLogPage({super.key, this.logId, this.initialRegdNo});

  final int? logId;
  final String? initialRegdNo;

  @override
  ConsumerState<GunLogPage> createState() => _GunLogPageState();
}

class _GunLogPageState extends ConsumerState<GunLogPage> {
  final _regdNoController = TextEditingController();
  final _horizontalWearController = TextEditingController();
  final _verticalWearController = TextEditingController();
  final _unitController = TextEditingController();
  final _systemController = TextEditingController();
  final _partsController = TextEditingController();
  final _mttrController = TextEditingController();
  final _efcController = TextEditingController();
  final _quarterOfLifeController = TextEditingController();
  final _notesController = TextEditingController();

  String? _gunType;
  String? _missionReliability;
  String? _equipmentStatus;
  DateTime? _dateOfInduction;
  DateTime? _lastStripInspection;
  DateTime? _nextStripInspectionDueDate;
  DateTime? _dateIn;
  DateTime? _dateOut;
  PlatformFile? _photo;
  PlatformFile? _issueVoucher;
  String? _existingIssueVoucherName;
  bool _isLoadingInitial = false;
  bool _loadedExisting = false;

  bool _existingEquipmentLocked = false;

  bool get _isEdit => widget.logId != null;
  bool get _identityLocked => _isEdit || _existingEquipmentLocked;

  @override
  void initState() {
    super.initState();
    _isLoadingInitial = widget.logId != null;
    final initialRegdNo = widget.initialRegdNo?.trim();
    if (!_isEdit && initialRegdNo != null && initialRegdNo.isNotEmpty) {
      _regdNoController.text = initialRegdNo;
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefillExistingEquipment());
    }
  }

  Future<void> _prefillExistingEquipment() async {
    await prefillEquipmentIfNeeded(
      ref: ref,
      category: LogCategory.gun,
      regdNo: widget.initialRegdNo,
      onFound: _applyEquipmentSearch,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_loadedExisting && widget.logId != null) {
      _loadedExisting = true;
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    try {
      final item = await ref
          .read(gunLogRepositoryProvider)
          .fetchGunLogById(widget.logId!);
      if (!mounted) return;
      setState(() {
        _gunType = item.gunType;
        _regdNoController.text = item.regdNo;
        _horizontalWearController.text = item.horizontalWear;
        _verticalWearController.text = item.verticalWear;
        _dateOfInduction = parseApiDate(item.dateOfInduction);
        _unitController.text = item.unit;
        _systemController.text = item.systemName;
        _partsController.text = item.parts;
        _mttrController.text = item.mttr;
        _efcController.text = item.efc;
        _quarterOfLifeController.text = item.quarterOfLife;
        _lastStripInspection = parseApiDate(item.lastStripInspection);
        _nextStripInspectionDueDate = parseApiDate(item.nextStripInspectionDueDate);
        _dateIn = parseApiDate(item.dateIn);
        _dateOut = parseApiDate(item.dateOut);
        _missionReliability = reverseMissionReliability(item.missionReliability);
        _equipmentStatus = item.equipmentStatus;
        _notesController.text = item.notesRemarks ?? '';
        _existingIssueVoucherName = item.issueVoucher;
        _isLoadingInitial = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoadingInitial = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  void dispose() {
    _regdNoController.dispose();
    _horizontalWearController.dispose();
    _verticalWearController.dispose();
    _unitController.dispose();
    _systemController.dispose();
    _partsController.dispose();
    _mttrController.dispose();
    _efcController.dispose();
    _quarterOfLifeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saveState = ref.watch(gunLogControllerProvider);
    final isSaving = saveState.isLoading;

    ref.listen(gunLogControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (item) {
          if ((previous?.isLoading ?? false) && item != null && context.mounted) {
            handleLogSaveSuccess(
              context: context,
              ref: ref,
              category: LogCategory.gun,
              logId: widget.logId,
              message: _isEdit
                  ? 'Gun log updated successfully'
                  : 'Gun log created successfully',
            );
          }
        },
        error: (error, _) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(error.toString())),
            );
          }
        },
      );
    });

    if (_isLoadingInitial) {
      return LogEntryScaffold(
        title: _isEdit ? 'Edit Gun Log' : 'Gun Log Entry',
        children: const [
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    return LogEntryScaffold(
      title: _isEdit ? 'Edit Gun Log' : 'Gun Log Entry',
      saveLabel: isSaving ? 'SAVING...' : (_isEdit ? 'UPDATE LOG' : 'SAVE LOG'),
      onSave: isSaving ? null : _submit,
      children: [
        SectionCard(
          title: 'Equipment Information',
          children: [
            TwoColumnFields(
              left: DropdownField(
                label: 'Type',
                hint: 'Select Type',
                isRequired: true,
                items: DummyData.gunTypeOptions,
                value: _gunType,
                enabled: !_identityLocked,
                onChanged: (value) => setState(() => _gunType = value),
              ),
              right: AppTextField(
                controller: _regdNoController,
                label: 'Regd No.',
                hint: 'Enter Number',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
            const FieldSpacer(),
            TwoColumnFields(
              left: AppTextField(
                controller: _horizontalWearController,
                label: 'Horizontal Wear',
                hint: 'Enter Details',
              ),
              right: AppTextField(
                controller: _verticalWearController,
                label: 'Vertical Wear',
                hint: 'Enter Details',
              ),
            ),
            const FieldSpacer(),
            TwoColumnFields(
              left: DateField(
                label: 'Date of Induction',
                isRequired: true,
                value: _dateOfInduction,
                enabled: !_identityLocked,
                onDateSelected: (date) => setState(() => _dateOfInduction = date),
              ),
              right: AppTextField(
                controller: _unitController,
                label: 'Unit',
                hint: 'Enter Unit',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
          ],
        ),
        SectionCard(
          title: 'Defect Details',
          children: [
            SingleField(
              child: AppTextField(
                controller: _systemController,
                label: 'System',
                hint: 'Enter Details',
                isRequired: true,
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _partsController,
                label: 'Parts',
                hint: 'Enter parts name',
                isRequired: true,
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _mttrController,
                label: 'MTTR',
                hint: 'Enter MTTR',
              ),
            ),
          ],
        ),
        SectionCard(
          title: 'Maintenance Details',
          children: [
            SingleField(
              child: AppTextField(
                controller: _efcController,
                label: 'EFC',
                hint: 'Enter EFC',
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _quarterOfLifeController,
                label: 'Quarter of Life',
                hint: 'Enter Quarter of Life',
              ),
            ),
            TwoColumnFields(
              left: DateField(
                label: 'Last Strip Inspection',
                value: _lastStripInspection,
                onDateSelected: (date) => setState(() => _lastStripInspection = date),
              ),
              right: DateField(
                label: 'Next Strip Inspection Due Date',
                isRequired: true,
                value: _nextStripInspectionDueDate,
                onDateSelected: (date) =>
                    setState(() => _nextStripInspectionDueDate = date),
              ),
            ),
            const FieldSpacer(),
            TwoColumnFields(
              left: DateField(
                label: 'Date In',
                isRequired: true,
                value: _dateIn,
                onDateSelected: (date) => setState(() => _dateIn = date),
              ),
              right: DateField(
                label: 'Date Out',
                isRequired: true,
                value: _dateOut,
                onDateSelected: (date) => setState(() => _dateOut = date),
              ),
            ),
          ],
        ),
        AdditionalInfoSection(
          equipmentStatusOptions: DummyData.eqptStatusOptionsGun,
          missionReliabilityValue: _missionReliability,
          equipmentStatusValue: _equipmentStatus,
          onMissionReliabilityChanged: (value) =>
              setState(() => _missionReliability = value),
          onEquipmentStatusChanged: (value) =>
              setState(() => _equipmentStatus = value),
          onPhotoSelected: (file) => setState(() => _photo = file),
          photoSelectedText: _photo?.name,
          onIssueVoucherSelected: (file) => setState(() => _issueVoucher = file),
          issueVoucherSelectedText:
              _issueVoucher?.name ?? _existingIssueVoucherName,
          notesController: _notesController,
        ),
      ],
    );
  }

  void _applyEquipmentSearch(EquipmentSearchResult result) {
    final data = EquipmentPrefillData.fromResult(result);
    if (data == null) return;

    setState(() {
      _existingEquipmentLocked = true;
      _gunType = matchGunTypeOption(data.equipmentName);
      _regdNoController.text = data.regdNo;
      if (data.horizontalWear != null && data.horizontalWear!.isNotEmpty) {
        _horizontalWearController.text = data.horizontalWear!;
      }
      if (data.verticalWear != null && data.verticalWear!.isNotEmpty) {
        _verticalWearController.text = data.verticalWear!;
      }
      _dateOfInduction = data.dateOfIssue;
      if (data.unit != null && data.unit!.isNotEmpty) {
        _unitController.text = data.unit!;
      }
      if (data.systemName != null && data.systemName!.isNotEmpty) {
        _systemController.text = data.systemName!;
      }
      if (data.partsUsed != null && data.partsUsed!.isNotEmpty) {
        _partsController.text = data.partsUsed!;
      }
      if (data.mttr != null && data.mttr!.isNotEmpty) {
        _mttrController.text = data.mttr!;
      }
      if (data.efc != null && data.efc!.isNotEmpty) {
        _efcController.text = data.efc!;
      }
      if (data.quarterOfLife != null && data.quarterOfLife!.isNotEmpty) {
        _quarterOfLifeController.text = data.quarterOfLife!;
      }
      _lastStripInspection = data.lastStripInspection;
      _nextStripInspectionDueDate = data.nextStripInspectionDueDate;
      if (data.missionReliability != null && data.missionReliability!.isNotEmpty) {
        _missionReliability = reverseMissionReliability(data.missionReliability);
      }
      _equipmentStatus = matchDropdownOption(
        data.equipmentStatus,
        DummyData.eqptStatusOptionsGun,
      );
      if (data.notesRemarks != null && data.notesRemarks!.isNotEmpty) {
        _notesController.text = data.notesRemarks!;
      }
    });
  }

  Future<void> _submit() async {
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final request = GunLogRequest(
      gunType: _gunType!,
      regdNo: _regdNoController.text.trim(),
      horizontalWear: _horizontalWearController.text.trim(),
      verticalWear: _verticalWearController.text.trim(),
      dateOfInduction: _dateOfInduction!,
      unit: _unitController.text.trim(),
      systemName: _systemController.text.trim(),
      parts: _partsController.text.trim(),
      mttr: _mttrController.text.trim(),
      efc: _efcController.text.trim(),
      quarterOfLife: _quarterOfLifeController.text.trim(),
      lastStripInspection: _lastStripInspection!,
      nextStripInspectionDueDate: _nextStripInspectionDueDate!,
      dateIn: _dateIn!,
      dateOut: _dateOut!,
      equipmentStatus: _equipmentStatus!,
      missionReliability: _mapMissionReliability(_missionReliability!),
      notesRemarks: _notesController.text.trim(),
      photos: _photo == null ? const [] : [_photo!],
      issueVoucher: _issueVoucher,
    );

    if (_isEdit) {
      await ref
          .read(gunLogControllerProvider.notifier)
          .updateGunLog(widget.logId!, request);
    } else {
      await ref.read(gunLogControllerProvider.notifier).createGunLog(request);
    }
  }

  String? _validate() {
    if (_gunType == null) return 'Please select gun type';
    if (_regdNoController.text.trim().isEmpty) return 'Please enter regd number';
    if (_dateOfInduction == null) return 'Please select date of induction';
    if (_unitController.text.trim().isEmpty) return 'Please enter unit';
    if (_systemController.text.trim().isEmpty) return 'Please enter system';
    if (_partsController.text.trim().isEmpty) return 'Please enter parts';
    if (_lastStripInspection == null) return 'Please select last strip inspection date';
    if (_nextStripInspectionDueDate == null) {
      return 'Please select next strip inspection due date';
    }
    if (_dateIn == null || _dateOut == null) return 'Please select date in and date out';
    if (_missionReliability == null) return 'Please select mission reliability';
    if (_equipmentStatus == null) return 'Please select equipment status';
    return null;
  }

  String _mapMissionReliability(String value) {
    if (value.contains('(FMC)')) return 'FMC';
    if (value.contains('(PMC)')) return 'PMC';
    return 'NMC';
  }
}
