import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/enkhekh_theme.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final colors = EnkhekhColors.of(BabyTheme.unknown);
    final box = DecoratedBox(
      decoration: BoxDecoration(
        color: gradient == null ? (color ?? Colors.white) : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: borderColor ?? colors.line),
        boxShadow: const [BoxShadow(color: Color(0x08483043), blurRadius: 24, offset: Offset(0, 7))],
      ),
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return box;
    return Material(
      color: Colors.transparent,
      child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(21), child: box),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme.primary;
    final child = ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: c,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 8)],
          Flexible(child: Text(label)),
        ],
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final child = OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.secondary,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        side: BorderSide(color: colors.primary.withValues(alpha: 0.18)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, size: 16), const SizedBox(width: 8)],
          Flexible(child: Text(label)),
        ],
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: child) : child;
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.05,
        color: color ?? Theme.of(context).colorScheme.secondary,
      ),
    );
  }
}

class PageIntro extends StatelessWidget {
  const PageIntro({super.key, required this.eyebrow, required this.title, required this.desc, this.action});
  final String eyebrow;
  final String title;
  final String desc;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Eyebrow(eyebrow),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 7),
                    Text(title, style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, letterSpacing: -1.05, height: 1.2, color: ink)),
                    const SizedBox(height: 9),
                    Text(desc, style: TextStyle(fontSize: 11, height: 1.65, color: Theme.of(context).hintColor)),
                  ],
                ),
              ),
              ?action,
            ],
          ),
        ],
      ),
    );
  }
}

class SectionHead extends StatelessWidget {
  const SectionHead({super.key, required this.title, this.actionLabel, this.onAction, this.accent});
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool? accent;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        children: [
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: -0.62)),
                  if (accent == true)
                    TextSpan(text: ' ♡', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 18, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          ),
          if (actionLabel != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.secondary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 32),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 11),
              ),
              child: Row(children: [Text(actionLabel!), const Icon(Icons.arrow_forward, size: 14)]),
            ),
        ],
      ),
    );
  }
}

class IconBox extends StatelessWidget {
  const IconBox({super.key, required this.icon, this.color, this.bg, this.size = 39});
  final IconData icon;
  final Color? color;
  final Color? bg;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: bg ?? c.primary.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(13)),
      child: Icon(icon, color: color ?? c.secondary, size: size * 0.48),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.selected = false, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? c.primary.withValues(alpha: 0.12) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? c.primary.withValues(alpha: 0.45) : c.primary.withValues(alpha: 0.12)),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: selected ? c.secondary : const Color(0xFF87798A)),
        ),
      ),
    );
  }
}

class BadgeChip extends StatelessWidget {
  const BadgeChip(this.label, {super.key, this.good = false, this.alert = false});
  final String label;
  final bool good;
  final bool alert;

  @override
  Widget build(BuildContext context) {
    Color bg = Theme.of(context).colorScheme.primary.withValues(alpha: 0.12);
    Color fg = Theme.of(context).colorScheme.secondary;
    if (good) {
      bg = const Color(0xFFEAF8F2);
      fg = const Color(0xFF24886E);
    } else if (alert) {
      bg = const Color(0xFFFFF0F0);
      fg = const Color(0xFFC65763);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: fg)),
    );
  }
}

Future<T?> showEnkhekhSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
  String? subtitle,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(29))),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height * 0.91),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 11),
                Container(width: 38, height: 4, decoration: BoxDecoration(color: const Color(0xFFE3DCE3), borderRadius: BorderRadius.circular(99))),
                Padding(
                  padding: const EdgeInsets.fromLTRB(19, 15, 12, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                            if (subtitle != null) ...[
                              const SizedBox(height: 4),
                              Text(subtitle, style: TextStyle(fontSize: 12, color: Theme.of(ctx).hintColor, height: 1.5)),
                            ],
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: IconButton.styleFrom(backgroundColor: const Color(0xFFF7F5F8)),
                        icon: const Icon(Icons.close, size: 18, color: Color(0xFF817B87)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(19, 18, 19, 27),
                    child: child,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF6F6B78))),
    );
  }
}

InputDecoration enkhekhInput(String hint) {
  return InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 13),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE9E5EB))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFFE9E5EB))),
  );
}

class WarningCallout extends StatelessWidget {
  const WarningCallout(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6F6),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFF7DCDD)),
      ),
      child: Text(text, style: const TextStyle(fontSize: 11, height: 1.7, color: Color(0xFFBA5964))),
    );
  }
}

class SoftCallout extends StatelessWidget {
  const SoftCallout(this.text, {super.key, this.color});
  final String text;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text, style: TextStyle(fontSize: 11, height: 1.65, color: color ?? const Color(0xFF7D7783))),
    );
  }
}

double tabBarOverlap(BuildContext context) => 76 + MediaQuery.paddingOf(context).bottom;

EdgeInsets tabListPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(18, 8, 18, tabBarOverlap(context) + 24);

void toast(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: error ? const Color(0xFFAE4F5B) : const Color(0xFF2A2732),
    ),
  );
}

class DigitFormatter extends TextInputFormatter {
  DigitFormatter({this.maxLength = 8});
  final int maxLength;
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final clipped = digits.length > maxLength ? digits.substring(0, maxLength) : digits;
    return TextEditingValue(text: clipped, selection: TextSelection.collapsed(offset: clipped.length));
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.pct, this.height = 8});
  final double pct;
  final double height;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: LinearProgressIndicator(
        value: (pct / 100).clamp(0, 1),
        minHeight: height,
        backgroundColor: const Color(0xFFF4E8EF),
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.desc, this.action, this.onAction});
  final IconData icon;
  final String title;
  final String desc;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          IconBox(icon: icon, size: 48),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
          const SizedBox(height: 7),
          Text(desc, textAlign: TextAlign.center, style: TextStyle(fontSize: 11, height: 1.7, color: Theme.of(context).hintColor)),
          if (action != null) ...[
            const SizedBox(height: 16),
            SecondaryButton(label: action!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}
