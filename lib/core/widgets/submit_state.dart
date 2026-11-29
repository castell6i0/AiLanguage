import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../error/failure.dart';
import '../result/result.dart';

mixin SubmitState<W extends ConsumerStatefulWidget> on ConsumerState<W> {
  bool busy = false;
  Failure? failure;

  Future<bool> submit(Future<Result<Object?>> Function() action) async {
    if (busy) return false;
    FocusScope.of(context).unfocus();
    setState(() {
      busy = true;
      failure = null;
    });
    final result = await action();
    if (!mounted) return false;
    setState(() {
      busy = false;
      failure = switch (result) {
        Err(:final failure) => failure,
        Ok() => null,
      };
    });
    return result.isOk;
  }
}
