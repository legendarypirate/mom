import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/enkhekh_theme.dart';

// ---------------------------------------------------------------- Page frame

/// Page background: soft at the top, plain from about 420 px down.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.bg,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 420,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.soft, c.bg]),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Space above the page title, inside the safe area.
double pageTop(BuildContext context) => MediaQuery.viewPaddingOf(context).top > 0 ? 12 : 28;

EdgeInsets tabListPadding(BuildContext context) => EdgeInsets.fromLTRB(20, pageTop(context), 20, 28);

/// Scrolling body of a main tab. With [onRefresh] it can be pulled down, also
/// when the content is shorter than the screen.
class TabPage extends StatelessWidget {
  const TabPage({super.key, required this.children, this.onRefresh, this.topOffset = 0});
  final List<Widget> children;
  final Future<String?> Function()? onRefresh;
  final double topOffset;

  @override
  Widget build(BuildContext context) {
    final padding = tabListPadding(context);
    final list = ListView(
      primary: false,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: padding.copyWith(top: padding.top + topOffset),
      children: children,
    );
    if (onRefresh == null) return list;
    return RefreshIndicator(
      color: context.colors.fill,
      backgroundColor: EnkhekhColors.paper,
      onRefresh: () async {
        final err = await guarded(onRefresh!);
        if (err != null && context.mounted) toast(context, err, error: true);
      },
      child: list,
    );
  }
}

/// A page opened on top of the tabs, with a back button and a title.
class SubPage extends StatelessWidget {
  const SubPage({super.key, required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageBackground(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(20, pageTop(context), 20, 28 + MediaQuery.viewPaddingOf(context).bottom),
            children: [
              Row(
                children: [
                  SquareIconButton(icon: Icons.chevron_left_rounded, label: 'Буцах', onTap: () => Navigator.maybePop(context)),
                  const SizedBox(width: 14),
                  Expanded(child: Semantics(header: true, child: Text(title, style: nunito(22, 30, 800)))),
                ],
              ),
              const SizedBox(height: 16),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: Semantics(header: true, child: Text(text, style: nunito(24, 32, 800))),
      );
}

// --------------------------------------------------------------------- Cards

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.color,
    this.borderColor,
    this.onTap,
    this.gradient,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final Gradient? gradient; // LEGACY

  @override
  Widget build(BuildContext context) {
    // The CSS border sits outside the padding, so the border is added to it.
    final content = Padding(padding: padding + const EdgeInsets.all(1), child: child);
    return Material(
      color: color ?? EnkhekhColors.paper,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor ?? context.colors.line),
      ),
      child: SizedBox(
        width: double.infinity,
        child: onTap == null ? content : InkWell(onTap: onTap, child: content),
      ),
    );
  }
}

/// A card of rows with a line between them.
class RowsCard extends StatelessWidget {
  const RowsCard({super.key, required this.rows});
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: context.colors.line),
            rows[i],
          ],
        ],
      ),
    );
  }
}

/// Card with a title that opens and closes its content.
class ExpandCard extends StatefulWidget {
  const ExpandCard({super.key, required this.title, required this.child, this.accent = false, this.minHeight = 58});
  final String title;
  final Widget child;
  final bool accent;
  final double minHeight;

  @override
  State<ExpandCard> createState() => _ExpandCardState();
}

class _ExpandCardState extends State<ExpandCard> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            expanded: _open,
            child: InkWell(
              onTap: () => setState(() => _open = !_open),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: widget.minHeight),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  child: Row(
                    children: [
                      Expanded(child: Text(widget.title, style: nunito(17, 24, 800, widget.accent ? c.strong : EnkhekhColors.ink))),
                      const SizedBox(width: 12),
                      Icon(_open ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 24, color: c.strong),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (_open) widget.child,
        ],
      ),
    );
  }
}

/// Green card: "this week".
class GoodCard extends StatelessWidget {
  const GoodCard({super.key, required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: EnkhekhColors.goodBg,
      borderColor: EnkhekhColors.goodBorder,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: nunito(17, 24, 800, EnkhekhColors.goodText)),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Red box with a warning icon. The text is always shown in full.
class WarningCallout extends StatelessWidget {
  const WarningCallout(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      radius: 16,
      color: EnkhekhColors.dangerBg,
      borderColor: EnkhekhColors.dangerBorder,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber_rounded, size: 22, color: EnkhekhColors.dangerText),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: nunito(15, 22, 600, EnkhekhColors.dangerBody))),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.desc, this.action, this.onAction});
  final IconData icon;
  final String title;
  final String desc;
  final String? action; // LEGACY
  final VoidCallback? onAction; // LEGACY

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppCard(
      child: Column(
        children: [
          IconTile(icon: icon, color: c.strong, bg: c.soft),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: nunito(17, 24, 800)),
          const SizedBox(height: 4),
          Text(desc, textAlign: TextAlign.center, style: nunito(15, 22, 600, EnkhekhColors.sub)),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- Buttons

class _WideButton extends StatelessWidget {
  const _WideButton({
    required this.label,
    required this.onPressed,
    required this.bg,
    required this.fg,
    this.icon,
    this.busy = false,
    this.height = 56,
    this.radius = 16,
    this.fontSize = 17,
    this.border,
    this.expand = true,
  });
  final bool expand;
  final String label;
  final VoidCallback? onPressed;
  final Color bg;
  final Color fg;
  final IconData? icon;
  final bool busy;
  final double height;
  final double radius;
  final double fontSize;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: expand ? double.infinity : null,
      child: TextButton(
        onPressed: busy ? null : onPressed,
        style: TextButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          disabledBackgroundColor: busy ? bg : bg.withValues(alpha: 0.5),
          disabledForegroundColor: fg,
          minimumSize: Size(48, height),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: border == null ? BorderSide.none : BorderSide(color: border!),
          ),
          textStyle: nunito(fontSize, fontSize + 7, 800),
        ),
        child: busy
            ? SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.6, color: fg, semanticsLabel: 'Түр хүлээнэ үү'),
              )
            : Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (icon != null) ...[Icon(icon, size: fontSize + 6), SizedBox(width: fontSize > 16 ? 10 : 8)],
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.height = 56,
    this.fontSize = 17,
    this.expand = true, // LEGACY
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final double height;
  final double fontSize;
  final bool expand;

  @override
  Widget build(BuildContext context) => _WideButton(
        label: label,
        onPressed: onPressed,
        icon: icon,
        busy: busy,
        height: height,
        fontSize: fontSize,
        expand: expand,
        bg: context.colors.fill,
        fg: EnkhekhColors.paper,
      );
}

/// Neutral button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon, this.expand = true});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand; // LEGACY

  @override
  Widget build(BuildContext context) =>
      _WideButton(label: label, onPressed: onPressed, icon: icon, expand: expand, bg: EnkhekhColors.neutral, fg: EnkhekhColors.ink);
}

class DangerButton extends StatelessWidget {
  const DangerButton({super.key, required this.label, required this.onPressed, this.icon, this.compact = false, this.outlined = false});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// The smaller size used inside cards.
  final bool compact;
  final bool outlined;

  @override
  Widget build(BuildContext context) => _WideButton(
        label: label,
        onPressed: onPressed,
        icon: icon,
        height: compact ? 50 : 56,
        radius: compact ? 14 : 16,
        fontSize: compact ? 16 : 17,
        bg: outlined ? EnkhekhColors.paper : EnkhekhColors.danger,
        fg: outlined ? EnkhekhColors.dangerText : EnkhekhColors.paper,
        border: outlined ? EnkhekhColors.dangerOutline : null,
      );
}

/// Text-only button, 48 high.
class LinkButton extends StatelessWidget {
  const LinkButton({super.key, required this.label, required this.onPressed, this.color, this.align = Alignment.center});
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final Alignment align;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color ?? context.colors.strong,
          minimumSize: const Size(48, 48),
          padding: EdgeInsets.zero,
          alignment: align,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          textStyle: nunito(16, 24, 800),
        ),
        child: Text(label),
      );
}

/// White square button with only an icon: back, week and month arrows.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 48,
    this.radius = 16,
    this.iconSize = 28,
    this.bg = EnkhekhColors.paper,
    this.fg,
    this.bordered = true,
  });
  final IconData icon;

  /// Read aloud, and shown on a long press.
  final String label;
  final VoidCallback? onTap;
  final double size;
  final double radius;
  final double iconSize;
  final Color bg;
  final Color? fg;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = fg ?? c.strong;
    return Tooltip(
      message: label,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: bordered ? BorderSide(color: c.line) : BorderSide.none,
        ),
        child: Semantics(
          button: true,
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, size: iconSize, color: onTap == null ? color.withValues(alpha: 0.35) : color),
            ),
          ),
        ),
      ),
    );
  }
}

/// Choice chip.
class Pill extends StatelessWidget {
  const Pill({super.key, required this.label, this.selected = false, this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? c.fill : EnkhekhColors.paper,
        clipBehavior: Clip.antiAlias,
        shape: StadiumBorder(side: BorderSide(color: selected ? c.fill : EnkhekhColors.choiceBorder)),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(label, style: nunito(15, 21, 800, selected ? EnkhekhColors.paper : EnkhekhColors.ink)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({super.key, required this.items, required this.value, required this.onChanged, this.fontSize = 16});

  /// (value, label)
  final List<(String, String)> items;
  final String value;
  final ValueChanged<String> onChanged;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: c.tabsBg, borderRadius: BorderRadius.circular(18)),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (key, label) in items)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: key == value,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Material(
                      color: key == value ? EnkhekhColors.paper : Colors.transparent,
                      borderRadius: BorderRadius.circular(15),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => onChanged(key),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 48),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Center(
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(label, style: nunito(fontSize, fontSize + 4, 800, key == value ? c.strong : c.tabsText)),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Rows and bits

/// Small status label.
class BadgeChip extends StatelessWidget {
  const BadgeChip(this.label, {super.key, this.good = false, this.alert = false});
  final String label;

  /// Green: read, answered.
  final bool good;

  /// Amber: waiting.
  final bool alert;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = good
        ? (EnkhekhColors.goodSoft, EnkhekhColors.goodText)
        : alert
            ? (EnkhekhColors.amberBg, EnkhekhColors.amberText)
            : (context.colors.fill, EnkhekhColors.paper);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Text(label, style: nunito(14, 21, 800, fg)),
    );
  }
}

class CountBadge extends StatelessWidget {
  const CountBadge(this.count, {super.key});
  final int count;

  @override
  Widget build(BuildContext context) => Container(
        constraints: const BoxConstraints(minWidth: 26),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: ShapeDecoration(color: context.colors.fill, shape: const StadiumBorder()),
        child: Text('$count', textAlign: TextAlign.center, style: nunito(14, 21, 800, EnkhekhColors.paper)),
      );
}

class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.color, required this.bg, this.size = 50});
  final IconData icon;
  final Color color;
  final Color bg;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
        child: Icon(icon, size: size * 0.54, color: color),
      );
}

/// Day and month on a soft tile.
class DateTile extends StatelessWidget {
  const DateTile({super.key, required this.day, required this.month, this.width = 68, this.daySize = 30});
  final int day;
  final int month;
  final double width;
  final double daySize;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: width,
      constraints: const BoxConstraints(minHeight: 72),
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text('$day', style: nunito(daySize, daySize + 6, 800, c.tileText))),
          FittedBox(fit: BoxFit.scaleDown, child: Text('$month-р сар', style: nunito(14, 20, 700, c.tileText))),
        ],
      ),
    );
  }
}

/// Label on the left, value on the right.
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 54),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: LayoutBuilder(
          builder: (context, box) => Row(
            children: [
              Expanded(child: Text(label, style: nunito(15, 22, 600, EnkhekhColors.sub))),
              const SizedBox(width: 14),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * 0.64),
                child: Text(value, textAlign: TextAlign.right, style: nunito(16, 24, 700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tappable row: icon, label, optional value, optional arrow.
class ActionRow extends StatelessWidget {
  const ActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.trailing,
    this.arrow = true,
    this.color,
    this.fontSize = 17,
    this.minHeight = 64,
  });
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool arrow;

  /// Colors the icon, label and arrow. By default only the icons are colored.
  final Color? color;
  final double fontSize;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? context.colors.strong;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 10),
            child: Row(
              children: [
                Icon(icon, size: 25, color: accent),
                const SizedBox(width: 14),
                Expanded(child: Text(label, style: nunito(fontSize, 24, color == null ? 700 : 800, color ?? EnkhekhColors.ink))),
                if (trailing != null) ...[const SizedBox(width: 10), trailing!],
                if (arrow) ...[const SizedBox(width: 8), Icon(Icons.chevron_right_rounded, size: 26, color: accent)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CheckRow extends StatelessWidget {
  const CheckRow({super.key, required this.label, required this.checked, required this.onTap, this.note, this.busy = false});
  final String label;
  final String? note;
  final bool checked;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      checked: checked,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.hairline))),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: checked && !busy ? EnkhekhColors.good : EnkhekhColors.paper,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(width: 2, color: checked ? EnkhekhColors.good : EnkhekhColors.fieldBorder),
                ),
                child: busy
                    ? Padding(
                        padding: const EdgeInsets.all(4),
                        child: CircularProgressIndicator(strokeWidth: 2, color: context.colors.fill),
                      )
                    : checked
                        ? const Icon(Icons.check_rounded, size: 20, color: EnkhekhColors.paper)
                        : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: nunito(16, 23, 700)),
                    if (note != null) Text(note!, style: nunito(14, 21, 600, EnkhekhColors.sub)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// (id, label, note, checked)
typedef CheckItem = ({String id, String label, String? note, bool checked});

/// Rows of tasks saved on the server. One is saved at a time, because every
/// save sends the whole list and two at once would lose one of them.
class CheckList extends StatefulWidget {
  const CheckList({super.key, required this.items, required this.onToggle});
  final List<CheckItem> items;
  final Future<String?> Function(String id) onToggle;

  @override
  State<CheckList> createState() => _CheckListState();
}

class _CheckListState extends State<CheckList> {
  // Shared by all lists: the checklist page shows two of them.
  static bool _saving = false;
  String? _busyId;

  Future<void> _toggle(String id) async {
    if (_saving) return;
    _saving = true;
    setState(() => _busyId = id);
    final String? err;
    try {
      err = await guarded(() => widget.onToggle(id));
    } finally {
      _saving = false;
    }
    if (!mounted) return;
    setState(() => _busyId = null);
    if (err != null) toast(context, err, error: true);
  }

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final item in widget.items)
            CheckRow(
              label: item.label,
              note: item.note,
              checked: item.checked,
              busy: _busyId == item.id,
              onTap: () => _toggle(item.id),
            ),
        ],
      );
}

/// A number on a soft tile with its text.
class NumberedPoint extends StatelessWidget {
  const NumberedPoint({super.key, required this.number, required this.text});
  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: c.soft, borderRadius: BorderRadius.circular(12)),
          child: Text('$number', style: nunito(16, 24, 800, c.tileText)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: nunito(16, 24, 600, EnkhekhColors.body))),
      ],
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.pct, this.height = 10});
  final double pct;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ClipRRect(
      borderRadius: BorderRadius.circular(99),
      child: LinearProgressIndicator(
        value: (pct / 100).clamp(0, 1),
        minHeight: height,
        backgroundColor: c.track,
        color: c.bar,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}

// -------------------------------------------------------------------- Inputs

class FieldLabel extends StatelessWidget {
  const FieldLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Text(text, style: nunito(16, 24, 700)),
      );
}

class FieldError extends StatelessWidget {
  const FieldError(this.message, {super.key, this.top = 8});
  final String? message;
  final double top;

  @override
  Widget build(BuildContext context) {
    if (message == null || message!.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(top: top),
      child: Semantics(liveRegion: true, child: Text(message!, style: nunito(15, 22, 700, EnkhekhColors.dangerText))),
    );
  }
}

InputDecoration enkhekhInput(String hint) => InputDecoration(hintText: hint); // LEGACY

/// Text field with its label above and its error below.
class EnkField extends StatelessWidget {
  const EnkField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.error,
    this.invalid = false,
    this.suffix,
    this.focusNode,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.onChanged,
    this.onSubmitted,
    this.obscure = false,
    this.autofillHints,
    this.minLines = 1,
    this.maxLines = 1,
    this.maxLength,
    this.height = 56,
  });
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? error;

  /// Red border without a text of its own.
  final bool invalid;
  final Widget? suffix;
  final FocusNode? focusNode;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool obscure;
  final List<String>? autofillHints;
  final int minLines;
  final int maxLines;
  final int? maxLength;
  final double height;

  @override
  Widget build(BuildContext context) {
    final bad = invalid || (error != null && error!.isNotEmpty);
    final multi = maxLines > 1;
    OutlineInputBorder border(Color color, double width) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: color, width: width));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(child: FieldLabel(label)),
        Semantics(
          label: label,
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            keyboardType: keyboardType ?? (multi ? TextInputType.multiline : null),
            textCapitalization: multi ? TextCapitalization.sentences : TextCapitalization.none,
            inputFormatters: [...?inputFormatters, if (maxLength != null) LengthLimitingTextInputFormatter(maxLength)],
            textInputAction: textInputAction,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            obscureText: obscure,
            autofillHints: autofillHints,
            minLines: obscure ? 1 : minLines,
            maxLines: obscure ? 1 : maxLines,
            style: multi ? nunito(17, 26, 600) : nunito(18, 27, 700),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: multi ? nunito(17, 26, 600, EnkhekhColors.hint) : nunito(18, 27, 700, EnkhekhColors.hint),
              filled: true,
              fillColor: EnkhekhColors.paper,
              isDense: true,
              constraints: BoxConstraints(minHeight: height),
              contentPadding: multi
                  ? EdgeInsets.fromLTRB(15, 15, 15, math.max(15, height - 26 * minLines - 15))
                  : EdgeInsets.symmetric(horizontal: 15, vertical: (height - 27) / 2),
              suffixIcon: suffix,
              suffixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              enabledBorder: border(bad ? EnkhekhColors.danger : EnkhekhColors.fieldBorder, 1.5),
              focusedBorder: border(bad ? EnkhekhColors.danger : context.colors.fill, 2),
            ),
          ),
        ),
        FieldError(error),
      ],
    );
  }
}

/// Soft row that opens the date or time picker.
class PickerRow extends StatelessWidget {
  const PickerRow({super.key, required this.icon, required this.label, required this.value, required this.onTap});
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: c.soft,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Icon(icon, size: 24, color: c.strong),
                  const SizedBox(width: 12),
                  Text(label, style: nunito(16, 24, 700)),
                  const SizedBox(width: 12),
                  Expanded(child: Text(value, textAlign: TextAlign.right, style: nunito(16, 24, 800, c.strong))),
                  const SizedBox(width: 10),
                  Icon(Icons.keyboard_arrow_down_rounded, size: 22, color: c.strong),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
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

/// Weight: up to three digits and one or two decimals. A comma becomes a point.
class DecimalFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(',', '.');
    if (!RegExp(r'^(\d{1,3}(\.\d{0,2})?)?$').hasMatch(text)) return oldValue;
    return newValue.copyWith(text: text);
  }
}

// -------------------------------------------------------------------- Sheets

Future<T?> showEnkhekhSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
  bool closeButton = true,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: EnkhekhColors.paper,
    barrierColor: EnkhekhColors.barrier,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) {
      final keyboard = MediaQuery.viewInsetsOf(ctx).bottom;
      final safe = MediaQuery.viewPaddingOf(ctx);
      return Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(ctx).height - keyboard - safe.top - 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, closeButton ? 16 : 6),
                child: Row(
                  children: [
                    Expanded(child: Semantics(header: true, child: Text(title, style: nunito(22, 30, 800)))),
                    if (closeButton) ...[
                      const SizedBox(width: 12),
                      SquareIconButton(
                        icon: Icons.close_rounded,
                        label: 'Хаах',
                        onTap: () => Navigator.pop(ctx),
                        size: 44,
                        radius: 14,
                        iconSize: 24,
                        bg: EnkhekhColors.neutral,
                        fg: EnkhekhColors.sub,
                        bordered: false,
                      ),
                    ],
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 28 + (keyboard > 0 ? 0 : safe.bottom)),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

void toast(BuildContext context, String message, {bool error = false}) =>
    toastOn(ScaffoldMessenger.of(context), message, error: error);

void toastOn(ScaffoldMessengerState messenger, String message, {bool error = false}) {
  messenger.showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? EnkhekhColors.dangerText : EnkhekhColors.ink));
}

/// Runs an action that returns an error text, and turns anything unexpected
/// into a text too, so that no spinner is left turning.
Future<String?> guarded(Future<String?> Function() action) async {
  try {
    return await action();
  } catch (_) {
    return 'Алдаа гарлаа.';
  }
}

// ------------------------------------------------------------ LEGACY WIDGETS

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
