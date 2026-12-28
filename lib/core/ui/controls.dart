import 'package:material_ui/material_ui.dart';

import '../theme/tokens.dart';
import 'bidi_text.dart';

/// The outline for a field that is not an [AppField] - the ones inside dialogs
/// and sheets - so a dialog field has the same edge as a field on a screen.
OutlineInputBorder appFieldBorder(BuildContext context) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(Radii.md),
  borderSide: BorderSide(color: context.colors.borderStrong),
);

class AppButtons {
  const AppButtons._();

  static Widget primary(
    BuildContext context,
    String label,
    VoidCallback? onPressed,
  ) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: context.colors.accent,
        foregroundColor: context.colors.onAccent,
        disabledBackgroundColor: context.colors.borderStrong,
        disabledForegroundColor: context.colors.textFaint,
        textStyle: TypeScale.label.copyWith(
          fontSize: TypeScale.button.fontSize,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.xl,
          vertical: Space.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
        ),
      ),
      child: Text(label),
    );
  }

  static Widget tonal(
    BuildContext context,
    String label,
    VoidCallback? onPressed,
  ) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: context.colors.surfaceRaised,
        foregroundColor: context.colors.text,
        textStyle: TypeScale.label.copyWith(
          fontSize: TypeScale.button.fontSize,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: context.colors.border),
        ),
      ),
      child: Text(label),
    );
  }

  /// A destructive action: the same shape as [text], in the rejected colour.
  static Widget danger(
    BuildContext context,
    String label,
    VoidCallback? onPressed,
  ) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: context.colors.rejected,
        textStyle: TypeScale.label.copyWith(
          fontSize: TypeScale.button.fontSize,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
      ),
      child: Text(label),
    );
  }

  static Widget text(
    BuildContext context,
    String label,
    VoidCallback? onPressed,
  ) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: context.colors.accent,
        textStyle: TypeScale.label.copyWith(
          fontSize: TypeScale.button.fontSize,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
      ),
      child: Text(label),
    );
  }
}

/// Consistent text field: label above, bordered box, no floating label.
class AppField extends StatelessWidget {
  const AppField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.helper,
    this.error,
    this.maxLines = 1,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.obscure = false,
    this.suffix,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? helper;
  final String? error;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final bool obscure;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TypeScale.label.copyWith(color: context.colors.textMuted),
        ),
        const SizedBox(height: Space.sm),
        TextField(
          controller: controller,
          maxLines: obscure ? 1 : maxLines,
          obscureText: obscure,
          keyboardType: keyboardType,
          textCapitalization: textCapitalization,
          onSubmitted: onSubmitted,
          style: TypeScale.body,
          cursorColor: context.colors.accent,
          decoration: InputDecoration(
            isDense: true,
            hintText: hint,
            hintStyle: TypeScale.body.copyWith(color: context.colors.hint),
            filled: true,
            fillColor: context.colors.surface,
            suffixIcon: suffix,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.md,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: context.colors.borderStrong),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(
                color: error == null
                    ? context.colors.borderStrong
                    : context.colors.rejected,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(
                color: error == null
                    ? context.colors.accent
                    : context.colors.rejected,
              ),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              error!,
              style: TypeScale.label.copyWith(color: context.colors.rejected),
            ),
          )
        else if (helper != null)
          Padding(
            padding: const EdgeInsets.only(top: Space.xs),
            child: Text(
              helper!,
              style: TypeScale.label.copyWith(color: context.colors.textMuted),
            ),
          ),
      ],
    );
  }
}

/// Rounded sheet that matches the rest of the surface.
Future<T?> showAppSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surfaceRaised,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.lg,
            Space.sm,
            Space.lg,
            Space.lg,
          ),
          child: builder(context),
        ),
      ),
    ),
  );
}

/// Switch row with a label and optional supporting text.
class AppSwitchRow extends StatelessWidget {
  const AppSwitchRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label, style: TypeScale.body)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeThumbColor: context.colors.onAccent,
          activeTrackColor: context.colors.accent,
          inactiveThumbColor: context.colors.borderStrong,
          inactiveTrackColor: context.colors.surfaceRaised,
        ),
      ],
    );
  }
}

/// A selectable pill: one option among a few, used for modes and toggles.
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: Motion.fast,
        curve: Motion.curve,
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm,
        ),
        decoration: BoxDecoration(
          color: selected
              ? context.colors.accentSoft
              : context.colors.surfaceRaised,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(
            color: selected ? context.colors.accent : context.colors.border,
          ),
        ),
        child: BidiText(
          label,
          style: TypeScale.label.copyWith(
            color: selected ? context.colors.accent : context.colors.textMuted,
          ),
        ),
      ),
    );
  }
}

/// Select field that matches [AppField]: label above, bordered box.
class AppSelect<T> extends StatelessWidget {
  const AppSelect({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TypeScale.label.copyWith(color: context.colors.textMuted),
        ),
        const SizedBox(height: Space.sm),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          dropdownColor: context.colors.surfaceRaised,
          borderRadius: BorderRadius.circular(Radii.md),
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: context.colors.textMuted,
            size: Sizes.iconSm,
          ),
          style: TypeScale.body.copyWith(color: context.colors.text),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: context.colors.surface,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.md,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: context.colors.borderStrong),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: context.colors.borderStrong),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(Radii.md),
              borderSide: BorderSide(color: context.colors.accent),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Switch row with a label and optional supporting text.
