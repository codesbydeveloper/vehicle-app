import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:reactive_forms/reactive_forms.dart';

final loginFormProvider = Provider<FormGroup>((ref) {
  return FormGroup({
    'username': FormControl<String>(validators: [Validators.required]),
    'password': FormControl<String>(validators: [Validators.required]),
    'rememberMe': FormControl<bool>(value: false),
  });
});
