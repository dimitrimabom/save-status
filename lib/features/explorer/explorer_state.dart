import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/models.dart';

/// Source selector of the Status tab. `null` = All.
class SourceFilterController extends Notifier<StatusSource?> {
  @override
  StatusSource? build() => null;
  void set(StatusSource? s) => state = s;
}

final sourceFilterProvider =
    NotifierProvider<SourceFilterController, StatusSource?>(
      SourceFilterController.new,
    );

/// True while a tab is in selection mode: the shell hides its navigation so the contextual
/// bottom bar can take its place.
class ChromeHiddenController extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) {
    if (state != v) state = v;
  }
}

final chromeHiddenProvider = NotifierProvider<ChromeHiddenController, bool>(
  ChromeHiddenController.new,
);
