import 'package:flutter/widgets.dart';

import 'remember.dart';

TextEditingController rememberTextEditingController({String? initialText}) {
  return remember(
    () => TextEditingController(text: initialText),
    dispose: (controller) => controller.dispose(),
  );
}

FocusNode rememberFocusNode() {
  return remember(FocusNode.new, dispose: (focusNode) => focusNode.dispose());
}

ScrollController rememberScrollController({
  double initialScrollOffset = 0,
  bool keepScrollOffset = true,
  String? debugLabel,
}) {
  return remember(
    () => ScrollController(
      initialScrollOffset: initialScrollOffset,
      keepScrollOffset: keepScrollOffset,
      debugLabel: debugLabel,
    ),
    dispose: (controller) => controller.dispose(),
  );
}
