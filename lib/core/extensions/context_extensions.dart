import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

extension ContextExtensions on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  double get screenHeight => MediaQuery.sizeOf(this).height;
  EdgeInsets get viewPadding => MediaQuery.viewPaddingOf(this);
}

extension StringExtensions on String {
  String get capitalize =>
      isEmpty ? this : '${this[0].toUpperCase()}${substring(1)}';
}

extension DateTimeExtensions on DateTime {
  String get formatted => DateFormat('dd-MM-yyyy').format(this);
  String get displayDate => DateFormat('MMM dd, yyyy').format(this);
  String get timeDisplay => DateFormat('hh:mm a').format(this);
}
