import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/textfields/app_text_field.dart';
import '../../data/models/profile_models.dart';
import '../providers/profile_controller.dart';

Future<void> showChangePasswordDialog(BuildContext context, WidgetRef ref) async {
  final currentController = TextEditingController();
  final newController = TextEditingController();
  final confirmController = TextEditingController();
  var isSaving = false;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Change Password'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PasswordField(
                    controller: currentController,
                    label: 'Current Password',
                    hint: 'Enter current password',
                    isRequired: true,
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: newController,
                    label: 'New Password',
                    hint: 'Enter new password',
                    isRequired: true,
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: confirmController,
                    label: 'Confirm Password',
                    hint: 'Confirm new password',
                    isRequired: true,
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.of(dialogContext).pop(),
                child: const Text('Cancel'),
              ),
              PrimaryButton(
                label: isSaving ? 'SAVING...' : 'Update',
                onPressed: isSaving
                    ? null
                    : () async {
                        final error = _validatePasswordChange(
                          currentController.text,
                          newController.text,
                          confirmController.text,
                        );
                        if (error != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(error)),
                          );
                          return;
                        }

                        setDialogState(() => isSaving = true);
                        try {
                          await ref.read(profileControllerProvider.notifier).changePassword(
                                ChangePasswordRequest(
                                  currentPassword: currentController.text,
                                  newPassword: newController.text,
                                  confirmPassword: confirmController.text,
                                ),
                              );
                          if (dialogContext.mounted) {
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Password changed successfully'),
                              ),
                            );
                          }
                        } catch (error) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error.toString())),
                            );
                          }
                        } finally {
                          if (dialogContext.mounted) {
                            setDialogState(() => isSaving = false);
                          }
                        }
                      },
              ),
            ],
          );
        },
      );
    },
  );

  currentController.dispose();
  newController.dispose();
  confirmController.dispose();
}

String? _validatePasswordChange(
  String current,
  String newPassword,
  String confirm,
) {
  if (current.trim().isEmpty) return 'Please enter current password';
  if (newPassword.trim().isEmpty) return 'Please enter new password';
  if (confirm.trim().isEmpty) return 'Please confirm new password';
  if (newPassword != confirm) return 'New password and confirm password do not match';
  return null;
}
