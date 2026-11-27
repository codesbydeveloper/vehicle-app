import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';

Future<void> addIssueVoucherToFormData(
  FormData formData,
  PlatformFile? issueVoucher,
) async {
  if (issueVoucher?.path == null) return;

  formData.files.add(
    MapEntry(
      'issueVoucher',
      await MultipartFile.fromFile(
        issueVoucher!.path!,
        filename: issueVoucher.name,
      ),
    ),
  );
}
