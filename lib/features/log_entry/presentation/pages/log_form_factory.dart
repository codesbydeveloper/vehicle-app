import 'package:flutter/material.dart';

import '../models/log_category.dart';
import 'ee_mech/ee_mech_log_page.dart';
import 'gun/gun_log_page.dart';
import 'nsc/nsc_log_page.dart';
import 'opto/opto_log_page.dart';
import 'small_arms/small_arms_log_page.dart';
import 'tcm/tcm_log_page.dart';
import 'vehicle/vehicle_log_page.dart';

Widget buildLogFormPage(
  LogCategory category, {
  int? logId,
  String? initialRegdNo,
}) {
  switch (category) {
    case LogCategory.vehicle:
      return VehicleLogPage(logId: logId, initialRegdNo: initialRegdNo);
    case LogCategory.eeMech:
      return EeMechLogPage(logId: logId, initialRegdNo: initialRegdNo);
    case LogCategory.tcm:
      return TcmLogPage(logId: logId, initialRegdNo: initialRegdNo);
    case LogCategory.opto:
      return OptoLogPage(logId: logId, initialRegdNo: initialRegdNo);
    case LogCategory.nsc:
      return NscLogPage(logId: logId, initialRegdNo: initialRegdNo);
    case LogCategory.smallArms:
      return SmallArmsLogPage(logId: logId, initialRegdNo: initialRegdNo);
    case LogCategory.gun:
      return GunLogPage(logId: logId, initialRegdNo: initialRegdNo);
  }
}
