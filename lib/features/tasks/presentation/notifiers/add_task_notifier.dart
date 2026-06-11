import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/task_providers.dart';

// State notifier untuk handle form submit task baru
class AddTaskNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> submit({
    required String title,
    required String description,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(taskListProvider.notifier).addTask(
            title: title,
            description: description,
          ),
    );
  }
}
