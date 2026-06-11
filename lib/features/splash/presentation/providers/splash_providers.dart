import 'package:flutter_riverpod/flutter_riverpod.dart';

final appStartupProvider = FutureProvider.autoDispose<void>((ref) async {
  await Future.delayed(const Duration(milliseconds: 2200));
});
