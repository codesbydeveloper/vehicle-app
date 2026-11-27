import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/config/app_colors.dart';
import '../../../../../core/widgets/cards/section_card.dart';
import '../../../../../core/widgets/textfields/app_text_field.dart';
import '../../../../../core/widgets/textfields/form_fields.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../data/models/ee_mech_log_models.dart';
import '../../../data/repositories/ee_mech_log_repository.dart';
import '../../models/log_category.dart';
import '../../providers/ee_mech_log_controller.dart';
import '../../utils/log_form_helpers.dart';
import '../../utils/log_navigation_helpers.dart';
import '../../widgets/additional_info_section.dart';
import '../../../data/models/equipment_search_models.dart';
import '../../utils/equipment_search_helpers.dart';
import '../../widgets/log_entry_scaffold.dart';

class EeMechLogPage extends ConsumerStatefulWidget {
  const EeMechLogPage({super.key, this.logId, this.initialRegdNo});

  final int? logId;
  final String? initialRegdNo;

  @override
  ConsumerState<EeMechLogPage> createState() => _EeMechLogPageState();
}

class _EeMechLogPageState extends ConsumerState<EeMechLogPage> {
  final _nomenclatureController = TextEditingController();
  final _regdNoController = TextEditingController();
  final _engineNoController = TextEditingController();
  final _rotaryPumpNoController = TextEditingController();
  final _partsUsedController = TextEditingController();
  final _mtbfController = TextEditingController();
  final _ttrController = TextEditingController();
  final _hoursRunController = TextEditingController();
  final _notesController = TextEditingController();

  String? _grantType;
  String? _systemName;
  String? _missionReliability;
  String? _equipmentStatus;
  DateTime? _dateOfIssue;
  DateTime? _dateIn;
  DateTime? _dateOut;
  DateTime? _lastServiceDate;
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
      category: LogCategory.eeMech,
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
          .read(eeMechLogRepositoryProvider)
          .fetchEeMechLogById(widget.logId!);
      if (!mounted) return;
      setState(() {
        _nomenclatureController.text = item.nomenclature;
        _regdNoController.text = item.regdNo;
        _engineNoController.text = item.engineNo;
        _rotaryPumpNoController.text = item.rotaryPumpNo;
        _grantType = item.grantType;
        _dateOfIssue = parseApiDate(item.dateOfIssue);
        _systemName = item.systemName;
        _partsUsedController.text = item.partsUsed;
        _mtbfController.text = item.mtbf;
        _dateIn = parseApiDate(item.dateIn);
        _dateOut = parseApiDate(item.dateOut);
        _ttrController.text = item.ttr;
        _hoursRunController.text = item.hoursRun;
        _lastServiceDate = parseApiDate(item.lastServiceDate);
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
    _nomenclatureController.dispose();
    _regdNoController.dispose();
    _engineNoController.dispose();
    _rotaryPumpNoController.dispose();
    _partsUsedController.dispose();
    _mtbfController.dispose();
    _ttrController.dispose();
    _hoursRunController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final saveState = ref.watch(eeMechLogControllerProvider);
    final isSaving = saveState.isLoading;

    ref.listen(eeMechLogControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (item) {
          if ((previous?.isLoading ?? false) && item != null && context.mounted) {
            handleLogSaveSuccess(
              context: context,
              ref: ref,
              category: LogCategory.eeMech,
              logId: widget.logId,
              message: _isEdit
                  ? 'EE Mech log updated successfully'
                  : 'EE Mech log created successfully',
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
        title: _isEdit ? 'Edit EE Mech Log' : 'EE Mech Log Entry',
        children: const [
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    return LogEntryScaffold(
      title: _isEdit ? 'Edit EE Mech Log' : 'EE Mech Log Entry',
      saveLabel: isSaving ? 'SAVING...' : (_isEdit ? 'UPDATE LOG' : 'SAVE LOG'),
      onSave: isSaving ? null : _submit,
      children: [
        SectionCard(
          title: 'Equipment Information',
          children: [
            TwoColumnFields(
              left: AppTextField(
                controller: _nomenclatureController,
                label: 'Nomenclature',
                hint: 'Enter',
                isRequired: true,
                readOnly: _identityLocked,
              ),
              right: AppTextField(
                controller: _regdNoController,
                label: 'Regd No',
                hint: 'Enter Number',
                readOnly: _identityLocked,
              ),
            ),
            const FieldSpacer(),
            TwoColumnFields(
              left: AppTextField(
                controller: _engineNoController,
                label: 'Engine No.',
                hint: 'Enter Number',
                isRequired: true,
                readOnly: _identityLocked,
              ),
              right: AppTextField(
                controller: _rotaryPumpNoController,
                label: 'Rotary pump No.',
                hint: 'Enter Number',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
            const FieldSpacer(),
            TwoColumnFields(
              left: DropdownField(
                label: 'Grant',
                hint: 'Select',
                isRequired: true,
                items: DummyData.grantOptionsEeMech,
                value: _grantType,
                enabled: !_identityLocked,
                onChanged: (value) => setState(() => _grantType = value),
              ),
              right: DateField(
                label: 'Date of issue',
                isRequired: true,
                value: _dateOfIssue,
                enabled: !_identityLocked,
                onDateSelected: (date) => setState(() => _dateOfIssue = date),
              ),
            ),
          ],
        ),
        SectionCard(
          title: 'Defect Details',
          children: [
            SingleField(
              child: DropdownField(
                label: 'System',
                hint: 'Select Inspection System',
                isRequired: true,
                items: DummyData.eeMechSystemOptions,
                value: _systemName,
                onChanged: (value) => setState(() => _systemName = value),
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _partsUsedController,
                label: 'Parts used',
                hint: 'Enter parts name',
                isRequired: true,
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _mtbfController,
                label: 'MTBF',
                hint: 'Enter MTBF',
              ),
            ),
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
        SectionCard(
          title: 'Maintenance Details',
          footer: Text(
            _nextServiceDueLabel(),
            style: TextStyle(fontSize: 12, color: colors.grey600),
          ),
          children: [
            SingleField(
              child: AppTextField(
                controller: _ttrController,
                label: 'TTR',
                hint: 'Enter TTR',
                isRequired: true,
              ),
            ),
            TwoColumnFields(
              left: AppTextField(
                controller: _hoursRunController,
                label: 'Hours run',
                hint: 'Hours',
              ),
              right: DateField(
                label: 'Last Service Date',
                isRequired: true,
                value: _lastServiceDate,
                onDateSelected: (date) => setState(() => _lastServiceDate = date),
              ),
            ),
          ],
        ),
        AdditionalInfoSection(
          equipmentStatusOptions: DummyData.eqptStatusOptions,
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
      _nomenclatureController.text = data.equipmentName ?? '';
      _regdNoController.text = data.regdNo;
      _engineNoController.text = data.engineNo ?? '';
      _rotaryPumpNoController.text = data.rotaryPumpNo ?? '';
      _grantType = matchGrantOption(data.grantType, DummyData.grantOptionsEeMech);
      _dateOfIssue = data.dateOfIssue;
      _systemName = matchEeMechSystemOption(data.systemName);
      if (data.partsUsed != null && data.partsUsed!.isNotEmpty) {
        _partsUsedController.text = data.partsUsed!;
      }
      if (data.mtbf != null && data.mtbf!.isNotEmpty) {
        _mtbfController.text = data.mtbf!;
      }
      if (data.ttr != null && data.ttr!.isNotEmpty) {
        _ttrController.text = data.ttr!;
      }
      if (data.hoursRun != null && data.hoursRun!.isNotEmpty) {
        _hoursRunController.text = data.hoursRun!;
      }
      _lastServiceDate = data.lastServiceDate;
      if (data.missionReliability != null && data.missionReliability!.isNotEmpty) {
        _missionReliability = reverseMissionReliability(data.missionReliability);
      }
      _equipmentStatus = matchEquipmentStatusOption(data.equipmentStatus);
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

    final request = EeMechLogRequest(
      nomenclature: _nomenclatureController.text.trim(),
      regdNo: _regdNoController.text.trim(),
      engineNo: _engineNoController.text.trim(),
      rotaryPumpNo: _rotaryPumpNoController.text.trim(),
      grantType: _grantType!,
      dateOfIssue: _dateOfIssue!,
      systemName: _systemName!,
      partsUsed: _partsUsedController.text.trim(),
      mtbf: _mtbfController.text.trim(),
      dateIn: _dateIn!,
      dateOut: _dateOut!,
      ttr: _ttrController.text.trim(),
      hoursRun: _hoursRunController.text.trim(),
      lastServiceDate: _lastServiceDate!,
      equipmentStatus: _equipmentStatus!,
      missionReliability: _mapMissionReliability(_missionReliability!),
      notesRemarks: _notesController.text.trim(),
      photos: _photo == null ? const [] : [_photo!],
      issueVoucher: _issueVoucher,
    );

    if (_isEdit) {
      await ref
          .read(eeMechLogControllerProvider.notifier)
          .updateEeMechLog(widget.logId!, request);
    } else {
      await ref.read(eeMechLogControllerProvider.notifier).createEeMechLog(request);
    }
  }

  String? _validate() {
    if (_nomenclatureController.text.trim().isEmpty) return 'Please enter nomenclature';
    if (_engineNoController.text.trim().isEmpty) return 'Please enter engine number';
    if (_rotaryPumpNoController.text.trim().isEmpty) {
      return 'Please enter rotary pump number';
    }
    if (_grantType == null) return 'Please select grant';
    if (_dateOfIssue == null) return 'Please select date of issue';
    if (_systemName == null) return 'Please select system';
    if (_partsUsedController.text.trim().isEmpty) return 'Please enter parts used';
    if (_dateIn == null || _dateOut == null) return 'Please select date in and date out';
    if (_ttrController.text.trim().isEmpty) return 'Please enter TTR';
    if (_lastServiceDate == null) return 'Please select last service date';
    if (_missionReliability == null) return 'Please select mission reliability';
    if (_equipmentStatus == null) return 'Please select equipment status';
    return null;
  }

  String _nextServiceDueLabel() {
    if (_lastServiceDate == null) {
      return 'Next Service Due Date : Select Last Service Date first';
    }
    final next = DateTime(
      _lastServiceDate!.year,
      _lastServiceDate!.month + 6,
      _lastServiceDate!.day,
    );
    final day = next.day.toString().padLeft(2, '0');
    final month = _monthLabel(next.month);
    return 'Next Service Due Date : $day $month ${next.year}';
  }

  String _monthLabel(int month) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month - 1];
  }

  String _mapMissionReliability(String value) {
    if (value.contains('(FMC)')) return 'FMC';
    if (value.contains('(PMC)')) return 'PMC';
    return 'NMC';
  }
}
