import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// Centres its child in the app's content width on a wide display and leaves
/// it alone on a narrow one. The screen's own top bar stays full width above
/// it, so the app still reads as an app and not as a document.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: SizedBox(
        width: box.maxWidth > Sizes.contentWidth
            ? Sizes.contentWidth
            : box.maxWidth,
        height: box.maxHeight,
        child: child,
      ),
    ),
  );
}
