import 'package:file_picker/file_picker.dart' show PlatformFile;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/widgets/cards/section_card.dart';
import '../../../../../core/widgets/textfields/app_text_field.dart';
import '../../../../../core/widgets/textfields/form_fields.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../data/models/equipment_search_models.dart';
import '../../../data/models/opto_log_models.dart';
import '../../../data/repositories/opto_log_repository.dart';
import '../../models/log_category.dart';
import '../../providers/opto_log_controller.dart';
import '../../utils/equipment_search_helpers.dart';
import '../../utils/log_form_helpers.dart';
import '../../utils/log_navigation_helpers.dart';
import '../../widgets/additional_info_section.dart';
import '../../widgets/log_entry_scaffold.dart';

class OptoLogPage extends ConsumerStatefulWidget {
  const OptoLogPage({super.key, this.logId, this.initialRegdNo});

  final int? logId;
  final String? initialRegdNo;

  @override
  ConsumerState<OptoLogPage> createState() => _OptoLogPageState();
}

class _OptoLogPageState extends ConsumerState<OptoLogPage> {
  final _registrationNoController = TextEditingController();
  final _nomenclatureController = TextEditingController();
  final _defectController = TextEditingController();
  final _partsUsedController = TextEditingController();
  final _ttrController = TextEditingController();
  final _notesController = TextEditingController();

  String? _grantType;
  String? _missionReliability;
  String? _equipmentStatus;
  DateTime? _dateOfIssue;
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
      _registrationNoController.text = initialRegdNo;
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefillExistingEquipment());
    }
  }

  Future<void> _prefillExistingEquipment() async {
    await prefillEquipmentIfNeeded(
      ref: ref,
      category: LogCategory.opto,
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
          .read(optoLogRepositoryProvider)
          .fetchOptoLogById(widget.logId!);
      if (!mounted) return;
      setState(() {
        _registrationNoController.text = item.registrationNo;
        _nomenclatureController.text = item.nomenclature;
        _grantType = item.grantType;
        _dateOfIssue = parseApiDate(item.dateOfIssue);
        _defectController.text = item.defect;
        _partsUsedController.text = item.partsUsed;
        _ttrController.text = item.ttr;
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
    _registrationNoController.dispose();
    _nomenclatureController.dispose();
    _defectController.dispose();
    _partsUsedController.dispose();
    _ttrController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saveState = ref.watch(optoLogControllerProvider);
    final isSaving = saveState.isLoading;

    ref.listen(optoLogControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (item) {
          if ((previous?.isLoading ?? false) && item != null && context.mounted) {
            handleLogSaveSuccess(
              context: context,
              ref: ref,
              category: LogCategory.opto,
              logId: widget.logId,
              message: _isEdit
                  ? 'Opto log updated successfully'
                  : 'Opto log created successfully',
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
        title: _isEdit ? 'Edit Opto Log' : 'Opto Log Entry',
        children: const [
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    return LogEntryScaffold(
      title: _isEdit ? 'Edit Opto Log' : 'Opto Log Entry',
      saveLabel: isSaving ? 'SAVING...' : (_isEdit ? 'UPDATE LOG' : 'SAVE LOG'),
      onSave: isSaving ? null : _submit,
      children: [
        SectionCard(
          title: 'Equipment Information',
          children: [
            SingleField(
              child: AppTextField(
                controller: _registrationNoController,
                label: 'Registration No.',
                hint: 'Enter',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _nomenclatureController,
                label: 'Nomenclature',
                hint: 'Enter',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
            TwoColumnFields(
              left: DropdownField(
                label: 'Grant',
                hint: 'Select',
                isRequired: true,
                items: DummyData.grantOptionsOpto,
                value: _grantType,
                enabled: !_identityLocked,
                onChanged: (value) => setState(() => _grantType = value),
              ),
              right: DateField(
                label: 'Date Of issue',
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
              child: AppTextField(
                controller: _defectController,
                label: 'Defect',
                hint: 'Enter Details',
                isRequired: true,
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
          ],
        ),
        SectionCard(
          title: 'Maintenance Details',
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
      _registrationNoController.text = data.regdNo;
      _nomenclatureController.text = data.equipmentName ?? '';
      _grantType = matchGrantOption(data.grantType, DummyData.grantOptionsOpto);
      _dateOfIssue = data.dateOfIssue;
      if (data.defect != null && data.defect!.isNotEmpty) {
        _defectController.text = data.defect!;
      }
      if (data.partsUsed != null && data.partsUsed!.isNotEmpty) {
        _partsUsedController.text = data.partsUsed!;
      }
      if (data.ttr != null && data.ttr!.isNotEmpty) {
        _ttrController.text = data.ttr!;
      }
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

    final request = OptoLogRequest(
      registrationNo: _registrationNoController.text.trim(),
      nomenclature: _nomenclatureController.text.trim(),
      grantType: _grantType!,
      dateOfIssue: _dateOfIssue!,
      defect: _defectController.text.trim(),
      partsUsed: _partsUsedController.text.trim(),
      ttr: _ttrController.text.trim(),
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
          .read(optoLogControllerProvider.notifier)
          .updateOptoLog(widget.logId!, request);
    } else {
      await ref.read(optoLogControllerProvider.notifier).createOptoLog(request);
    }
  }

  String? _validate() {
    if (_registrationNoController.text.trim().isEmpty) {
      return 'Please enter registration number';
    }
    if (_nomenclatureController.text.trim().isEmpty) return 'Please enter nomenclature';
    if (_grantType == null) return 'Please select grant';
    if (_dateOfIssue == null) return 'Please select date of issue';
    if (_defectController.text.trim().isEmpty) return 'Please enter defect';
    if (_partsUsedController.text.trim().isEmpty) return 'Please enter parts used';
    if (_ttrController.text.trim().isEmpty) return 'Please enter TTR';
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
