import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/widgets/buttons/app_button.dart';
import '../../../../core/widgets/textfields/app_text_field.dart';
import '../../data/models/profile_models.dart';
import '../providers/profile_controller.dart';

Future<void> showEditProfileSheet(BuildContext context, WidgetRef ref) async {
  final profile = ref.read(profileControllerProvider).valueOrNull;
  if (profile == null) return;

  final fullNameController = TextEditingController(text: profile.fullName);
  final rankController = TextEditingController(text: profile.rank ?? '');
  final serviceNumberController = TextEditingController(text: profile.serviceNumber ?? '');
  final unitController = TextEditingController(text: profile.unit ?? '');
  final designationController = TextEditingController(text: profile.designation ?? '');
  final emailController = TextEditingController(text: profile.email);
  final phoneController = TextEditingController(text: profile.phoneNumber ?? '');
  var isSaving = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Edit Profile', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 16),
                  AppTextField(
                    controller: fullNameController,
                    label: 'Full Name',
                    hint: 'Enter full name',
                    isRequired: true,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: rankController,
                    label: 'Rank',
                    hint: 'Enter rank',
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: serviceNumberController,
                    label: 'Service Number',
                    hint: 'Enter service number',
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: unitController,
                    label: 'Unit',
                    hint: 'Enter unit',
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: designationController,
                    label: 'Designation',
                    hint: 'Enter designation',
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: emailController,
                    label: 'Email',
                    hint: 'Enter email',
                    isRequired: true,
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 12),
                  AppTextField(
                    controller: phoneController,
                    label: 'Phone Number',
                    hint: 'Enter phone number',
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    label: isSaving ? 'SAVING...' : 'Save Profile',
                    onPressed: isSaving
                        ? null
                        : () async {
                            if (fullNameController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter full name')),
                              );
                              return;
                            }
                            if (emailController.text.trim().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Please enter email')),
                              );
                              return;
                            }

                            setSheetState(() => isSaving = true);
                            try {
                              await ref.read(profileControllerProvider.notifier).updateProfile(
                                    UpdateProfileRequest(
                                      fullName: fullNameController.text.trim(),
                                      rank: rankController.text.trim(),
                                      serviceNumber: serviceNumberController.text.trim(),
                                      unit: unitController.text.trim(),
                                      designation: designationController.text.trim(),
                                      email: emailController.text.trim(),
                                      phoneNumber: phoneController.text.trim(),
                                    ),
                                  );
                              if (sheetContext.mounted) {
                                Navigator.of(sheetContext).pop();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Profile updated successfully'),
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
                              if (sheetContext.mounted) {
                                setSheetState(() => isSaving = false);
                              }
                            }
                          },
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  fullNameController.dispose();
  rankController.dispose();
  serviceNumberController.dispose();
  unitController.dispose();
  designationController.dispose();
  emailController.dispose();
  phoneController.dispose();
}
