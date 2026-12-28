import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';

/// The bar at the top of every screen. Flat, with a hairline bottom border.
///
/// It sits inside the body, so the status bar inset is handled by SafeArea
/// without fighting the Scaffold's app bar height.
class AppTopBar extends StatelessWidget {
  const AppTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions = const [],
    this.showBack = false,
    this.bottom,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;
  final bool showBack;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final subtitleWidget = subtitle == null
        ? null
        : Padding(
            padding: const EdgeInsets.only(top: Space.xxs),
            child: Text(
              subtitle!,
              style: TypeScale.label.copyWith(color: context.colors.textFaint),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          );
    final bar = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          decoration: BoxDecoration(
            color: context.colors.background,
            border: Border(bottom: BorderSide(color: context.colors.border)),
          ),
          child: SafeArea(
            bottom: false,
            child: SizedBox(
              height: Sizes.topBar,
              child: Row(
                children: [
                  if (showBack)
                    IconButton(
                      // Named, so a screen reader can find the way back, in
                      // the language the member is reading.
                      tooltip: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.arrow_back),
                      color: context.colors.textMuted,
                    )
                  else
                    const SizedBox(width: Space.lg),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TypeScale.titleLarge,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        ?subtitleWidget,
                      ],
                    ),
                  ),
                  ...actions,
                  const SizedBox(width: Space.sm),
                ],
              ),
            ),
          ),
        ),
        ?bottom,
      ],
    );
    if (!showBack) return bar;
    // Escape goes back, the way a browser and a desktop app expect. Focus sits
    // on the bar, so a dialog opened over it keeps the keyboard and closes on
    // its own Escape.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            Navigator.of(context).maybePop(),
      },
      child: Focus(autofocus: true, child: bar),
    );
  }
}

/// Chevron that points the right way in both LTR and RTL.
class DirectionalChevron extends StatelessWidget {
  const DirectionalChevron({super.key, this.color});

  final Color? color;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Transform.flip(
      flipX: rtl,
      child: Icon(
        Icons.chevron_right,
        size: Sizes.iconSm,
        color: color ?? context.colors.textFaint,
      ),
    );
  }
}
