import 'package:file_picker/file_picker.dart' show PlatformFile;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/config/app_colors.dart';
import '../../../../../core/widgets/cards/section_card.dart';
import '../../../../../core/widgets/textfields/app_text_field.dart';
import '../../../../../core/widgets/textfields/form_fields.dart';
import '../../../../shared/data/dummy_data.dart';
import '../../../data/models/vehicle_log_models.dart';
import '../../../data/repositories/vehicle_log_repository.dart';
import '../../models/log_category.dart';
import '../../providers/vehicle_log_controller.dart';
import '../../utils/log_form_helpers.dart';
import '../../utils/log_navigation_helpers.dart';
import '../../widgets/additional_info_section.dart';
import '../../../data/models/equipment_search_models.dart';
import '../../utils/equipment_search_helpers.dart';
import '../../widgets/log_entry_scaffold.dart';

class VehicleLogPage extends ConsumerStatefulWidget {
  const VehicleLogPage({super.key, this.logId, this.initialRegdNo});

  final int? logId;
  final String? initialRegdNo;

  @override
  ConsumerState<VehicleLogPage> createState() => _VehicleLogPageState();
}

class _VehicleLogPageState extends ConsumerState<VehicleLogPage> {
  final _makeTypeController = TextEditingController();
  final _baVehicleNumberController = TextEditingController();
  final _engineNoController = TextEditingController();
  final _chassisNoController = TextEditingController();
  final _rotaryPumpNoController = TextEditingController();
  final _kmInController = TextEditingController();
  final _mkbfController = TextEditingController();
  final _partsController = TextEditingController();
  final _notesController = TextEditingController();

  String? _vehicle;
  String? _systemName;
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
  int? _previousKmIn;

  bool get _isEdit => widget.logId != null;
  bool get _identityLocked => _isEdit || _existingEquipmentLocked;
  bool get _autoCalculateMkbf => _previousKmIn != null;

  @override
  void initState() {
    super.initState();
    _kmInController.addListener(_recalculateMkbf);
    _isLoadingInitial = widget.logId != null;
    final initialRegdNo = widget.initialRegdNo?.trim();
    if (!_isEdit && initialRegdNo != null && initialRegdNo.isNotEmpty) {
      _baVehicleNumberController.text = initialRegdNo;
      WidgetsBinding.instance.addPostFrameCallback((_) => _prefillExistingEquipment());
    }
  }

  Future<void> _prefillExistingEquipment() async {
    await prefillEquipmentIfNeeded(
      ref: ref,
      category: LogCategory.vehicle,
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
          .read(vehicleLogRepositoryProvider)
          .fetchVehicleLogById(widget.logId!);
      if (!mounted) return;
      setState(() {
        _vehicle = item.vehicle;
        _makeTypeController.text = item.makeAndType;
        _baVehicleNumberController.text = item.baVehicleNumber;
        _engineNoController.text = item.engineNo;
        _chassisNoController.text = item.chassisNo;
        _rotaryPumpNoController.text = item.rotaryPumpNo;
        _kmInController.text = item.kmIn.toString();
        _mkbfController.text = item.mkbf;
        _systemName = item.systemName;
        _partsController.text = item.partsUsed;
        _dateOfIssue = parseApiDate(item.dateOfIssue);
        _dateIn = parseApiDate(item.dateIn);
        _dateOut = parseApiDate(item.dateOut);
        _missionReliability = reverseMissionReliability(item.missionReliability);
        _equipmentStatus = item.equipmentStatus;
        _notesController.text = item.notesRemarks ?? '';
        _existingIssueVoucherName = item.issueVoucher;
        _isLoadingInitial = false;
      });
      await prefillEquipmentIfNeeded(
        ref: ref,
        category: LogCategory.vehicle,
        regdNo: item.baVehicleNumber,
        onFound: (result) {
          if (!mounted) return;
          setState(() {
            _previousKmIn = previousKmInFromSearch(
              result,
              currentLogId: widget.logId,
            );
          });
          _recalculateMkbf();
        },
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoadingInitial = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  void dispose() {
    _makeTypeController.dispose();
    _baVehicleNumberController.dispose();
    _engineNoController.dispose();
    _chassisNoController.dispose();
    _rotaryPumpNoController.dispose();
    _kmInController.dispose();
    _mkbfController.dispose();
    _partsController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final saveState = ref.watch(vehicleLogControllerProvider);
    final isSaving = saveState.isLoading;

    ref.listen(vehicleLogControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (item) {
          if ((previous?.isLoading ?? false) && item != null && context.mounted) {
            handleLogSaveSuccess(
              context: context,
              ref: ref,
              category: LogCategory.vehicle,
              logId: widget.logId,
              message: _isEdit
                  ? 'Vehicle log updated successfully'
                  : 'Vehicle log created successfully',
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
        title: _isEdit ? 'Edit Vehicle Log' : 'Vehicle Log Entry',
        children: const [
          Center(child: CircularProgressIndicator()),
        ],
      );
    }

    return LogEntryScaffold(
      title: _isEdit ? 'Edit Vehicle Log' : 'Vehicle Log Entry',
      saveLabel: isSaving ? 'SAVING...' : (_isEdit ? 'UPDATE LOG' : 'SAVE LOG'),
      onSave: isSaving ? null : _submit,
      children: [
        SectionCard(
          title: 'Vehicle Information',
          children: [
            SingleField(
              child: DropdownField(
                label: 'Vehicle',
                hint: 'Select Vehicle',
                isRequired: true,
                value: _vehicle,
                items: DummyData.vehicleOptions,
                enabled: !_identityLocked,
                onChanged: (value) => setState(() => _vehicle = value),
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _makeTypeController,
                label: 'Make & Type',
                hint: 'Make Type',
                readOnly: _identityLocked,
              ),
            ),
            SingleField(
              child: AppTextField(
                controller: _baVehicleNumberController,
                label: 'BA Vehicle Number',
                hint: 'Enter Vehicle Number',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
            TwoColumnFields(
              left: AppTextField(
                controller: _engineNoController,
                label: 'Engine No.',
                hint: 'Enter Number',
                isRequired: true,
                readOnly: _identityLocked,
              ),
              right: AppTextField(
                controller: _chassisNoController,
                label: 'Chassis No.',
                hint: 'Enter Number',
                isRequired: true,
                readOnly: _identityLocked,
              ),
            ),
            const FieldSpacer(),
            TwoColumnFields(
              left: AppTextField(
                controller: _rotaryPumpNoController,
                label: 'Rotary pump No.',
                hint: 'Enter Number',
                isRequired: true,
                readOnly: _identityLocked,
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
          title: 'Meter Reading',
          footer: _previousKmIn == null
              ? null
              : Text(
                  'Previous KM: $_previousKmIn  •  MKBF = present KM In − previous KM',
                  style: TextStyle(fontSize: 12, color: colors.grey600),
                ),
          children: [
            TwoColumnFields(
              left: AppTextField(
                controller: _kmInController,
                label: 'KM In',
                hint: '12540',
                isRequired: true,
                keyboardType: TextInputType.number,
                suffix: const Text('KM'),
              ),
              right: AppTextField(
                controller: _mkbfController,
                label: 'MKBF',
                hint: _autoCalculateMkbf ? 'Auto calculated' : 'Enter',
                isRequired: true,
                readOnly: _autoCalculateMkbf,
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
        SectionCard(
          title: 'Defect Details',
          footer: Text(
            _nextServiceDueLabel(),
            style: TextStyle(fontSize: 12, color: colors.grey600),
          ),
          children: [
            SingleField(
              child: DropdownField(
                label: 'System',
                hint: 'Select Inspection System',
                isRequired: true,
                value: _systemName,
                items: DummyData.vehicleSystemOptions,
                onChanged: (value) => setState(() => _systemName = value),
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
          equipmentStatusOptions: DummyData.vehStatusOptions,
          equipmentStatusLabel: 'Veh status',
          equipmentStatusHint: 'Select Veh Status',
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
      _previousKmIn = previousKmInFromSearch(
        result,
        currentLogId: widget.logId,
      );
      _vehicle = matchVehicleOption(data.equipmentName);
      _makeTypeController.text = data.makeAndType ?? data.equipmentName ?? '';
      _baVehicleNumberController.text = data.regdNo;
      _engineNoController.text = data.engineNo ?? '';
      _chassisNoController.text = data.chassisNo ?? '';
      _rotaryPumpNoController.text = data.rotaryPumpNo ?? '';
      _dateOfIssue = data.dateOfIssue;
      if (!_isEdit) {
        _kmInController.clear();
        _mkbfController.clear();
      }
      _systemName = matchVehicleSystemOption(data.systemName);
      if (data.partsUsed != null && data.partsUsed!.isNotEmpty) {
        _partsController.text = data.partsUsed!;
      }
      if (data.missionReliability != null && data.missionReliability!.isNotEmpty) {
        _missionReliability = reverseMissionReliability(data.missionReliability);
      }
      _equipmentStatus = matchVehicleStatusOption(data.equipmentStatus);
      if (data.notesRemarks != null && data.notesRemarks!.isNotEmpty) {
        _notesController.text = data.notesRemarks!;
      }
    });
    _recalculateMkbf();
  }

  void _recalculateMkbf() {
    final previous = _previousKmIn;
    if (previous == null) return;

    final current = int.tryParse(_kmInController.text.trim());
    final next = current == null ? '' : (current - previous).toString();
    if (_mkbfController.text != next) {
      _mkbfController.text = next;
    }
  }

  Future<void> _submit() async {
    final error = _validate();
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    final request = VehicleLogRequest(
      vehicle: _vehicle!,
      makeAndType: _makeTypeController.text.trim(),
      baVehicleNumber: _baVehicleNumberController.text.trim(),
      engineNo: _engineNoController.text.trim(),
      chassisNo: _chassisNoController.text.trim(),
      rotaryPumpNo: _rotaryPumpNoController.text.trim(),
      dateOfIssue: _dateOfIssue!,
      kmIn: int.parse(_kmInController.text.trim()),
      mkbf: _mkbfController.text.trim(),
      systemName: _systemName!,
      partsUsed: _partsController.text.trim(),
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
          .read(vehicleLogControllerProvider.notifier)
          .updateVehicleLog(widget.logId!, request);
    } else {
      await ref.read(vehicleLogControllerProvider.notifier).createVehicleLog(request);
    }
  }

  String? _validate() {
    if (_vehicle == null) return 'Please select vehicle';
    if (_baVehicleNumberController.text.trim().isEmpty) {
      return 'Please enter BA vehicle number';
    }
    if (_engineNoController.text.trim().isEmpty) return 'Please enter engine number';
    if (_chassisNoController.text.trim().isEmpty) return 'Please enter chassis number';
    if (_rotaryPumpNoController.text.trim().isEmpty) {
      return 'Please enter rotary pump number';
    }
    if (_dateOfIssue == null) return 'Please select date of issue';
    if (_kmInController.text.trim().isEmpty) return 'Please enter KM In';
    if (int.tryParse(_kmInController.text.trim()) == null) {
      return 'KM In must be a number';
    }
    if (_autoCalculateMkbf) {
      final currentKm = int.parse(_kmInController.text.trim());
      if (currentKm < _previousKmIn!) {
        return 'KM In must be greater than or equal to previous KM ($_previousKmIn)';
      }
    }
    if (_mkbfController.text.trim().isEmpty) {
      return _autoCalculateMkbf
          ? 'Enter KM In to calculate MKBF'
          : 'Please enter MKBF';
    }
    if (_systemName == null) return 'Please select system';
    if (_partsController.text.trim().isEmpty) return 'Please enter parts used';
    if (_dateIn == null || _dateOut == null) return 'Please select date in and date out';
    if (_missionReliability == null) return 'Please select mission reliability';
    if (_equipmentStatus == null) return 'Please select vehicle status';
    return null;
  }

  String _nextServiceDueLabel() {
    if (_dateOut == null) {
      return 'Next Service Due Date : Select Date Out first';
    }
    final next = DateTime(_dateOut!.year, _dateOut!.month + 6, _dateOut!.day);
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
