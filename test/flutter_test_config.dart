import 'dart:async';

import 'package:assamcrossword/services/support_service.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  // Google Play payments do not exist in tests.
  SupportService.enabled = false;
  await testMain();
}
