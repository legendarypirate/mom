import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/enkhekh_theme.dart';
import 'petals.dart';

// ---------------------------------------------------------------- Page frame

/// The page: a soft gradient, three lights and falling petals. It goes around
/// the Scaffold, so it also lies under the bottom menu and never scrolls.
class PageBackground extends StatelessWidget {
  const PageBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(child: CustomPaint(painter: _PagePainter(c))),
        Petals(colors: c.petals),
        child,
      ],
    );
  }
}

class _PagePainter extends CustomPainter {
  _PagePainter(this.colors);
  final EnkhekhColors colors;

  @override
  void paint(Canvas canvas, Size size) {
    final page = Offset.zero & size;
    canvas.clipRect(page);
    canvas.drawRect(
      page,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors.page,
          stops: const [0, 0.45, 1],
        ).createShader(page),
    );
    for (final (i, (x, y, radius)) in const [(0.92, 0.04, 260.0), (0.0, 0.46, 300.0), (1.0, 0.82, 300.0)].indexed) {
      drawGlow(canvas, Offset(x * size.width, y * size.height), radius, colors.glow[i]);
    }
  }

  @override
  bool shouldRepaint(_PagePainter old) => old.colors != colors;
}

/// A round light that fades out to its edge.
void drawGlow(Canvas canvas, Offset center, double radius, Color color) {
  final circle = Rect.fromCircle(center: center, radius: radius);
  canvas.drawCircle(
    center,
    radius,
    Paint()..shader = RadialGradient(colors: [color, color.withValues(alpha: 0)]).createShader(circle),
  );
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
      backgroundColor: context.colors.sheet.first,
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
    return PageBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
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

/// Tells the shared widgets that they stand on a pop-up and not on a page.
class _OnSheet extends InheritedWidget {
  const _OnSheet({required super.child});

  static bool of(BuildContext context) => context.getInheritedWidgetOfExactType<_OnSheet>() != null;

  @override
  bool updateShouldNotify(_OnSheet old) => false;
}

/// See-through glass on a page, a light plain surface on a pop-up. Taps still
/// show their ripple. With [color] it is solid.
class GlassBox extends StatelessWidget {
  const GlassBox({super.key, required this.child, this.radius = 20, this.shape, this.color, this.borderColor});
  final Widget child;
  final double radius;

  /// Instead of rounded corners with [radius].
  final OutlinedBorder? shape;
  final Color? color;
  final Color? borderColor;

  static const border = 1.5;
  static const solidBorder = 1.0;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sheet = _OnSheet.of(context);
    return Material(
      type: MaterialType.transparency,
      clipBehavior: Clip.antiAlias,
      shape: (shape ?? RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius))).copyWith(
        side: BorderSide(color: borderColor ?? (sheet ? c.track : c.glassLine), width: color == null ? border : solidBorder),
      ),
      child: Ink(
        decoration: BoxDecoration(
          color: color ?? (sheet ? EnkhekhColors.light : null),
          gradient: color == null && !sheet ? c.glassGradient : null,
        ),
        child: child,
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.radius = 20,
    this.color,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    // The CSS border sits outside the padding, so the border is added to it.
    final content = Padding(
      padding: padding + EdgeInsets.all(color == null ? GlassBox.border : GlassBox.solidBorder),
      child: child,
    );
    return SizedBox(
      width: double.infinity,
      child: GlassBox(
        radius: radius,
        color: color,
        borderColor: borderColor,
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
            if (i > 0) Divider(height: 1, thickness: 1, color: context.colors.track),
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
                      Expanded(child: Text(widget.title, style: nunito(17, 24, 800, widget.accent ? c.strong : context.colors.ink))),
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
  const EmptyState({super.key, required this.icon, required this.title, required this.desc});
  final IconData icon;
  final String title;
  final String desc;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          IconTile(icon: icon),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: nunito(17, 24, 800)),
          const SizedBox(height: 4),
          Text(desc, textAlign: TextAlign.center, style: nunito(15, 22, 600, context.colors.sub)),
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
  });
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
      width: double.infinity,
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
    this.radius = 16,
    this.fontSize = 17,
  });
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool busy;
  final double height;
  final double radius;
  final double fontSize;

  @override
  Widget build(BuildContext context) => _WideButton(
        label: label,
        onPressed: onPressed,
        icon: icon,
        busy: busy,
        height: height,
        radius: radius,
        fontSize: fontSize,
        bg: context.colors.fill,
        fg: EnkhekhColors.paper,
      );
}

/// Neutral button.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) =>
      _WideButton(label: label, onPressed: onPressed, icon: icon, bg: context.colors.tint, fg: context.colors.ink);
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
        bg: outlined ? Colors.transparent : EnkhekhColors.danger,
        fg: outlined ? EnkhekhColors.dangerText : EnkhekhColors.paper,
        border: outlined ? EnkhekhColors.dangerOutline : null,
      );
}

/// Text-only button, 48 high.
class LinkButton extends StatelessWidget {
  const LinkButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color,
    this.align = Alignment.center,
    this.arrow = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final Color? color;
  final Alignment align;
  final bool arrow;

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
        child: arrow
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [Flexible(child: Text(label)), const SizedBox(width: 2), const Icon(Icons.chevron_right_rounded, size: 24)],
              )
            : Text(label, textAlign: align == Alignment.center ? TextAlign.center : null),
      );
}

/// Square button with only an icon: back, close, week and month arrows.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 48,
    this.radius = 16,
    this.iconSize = 28,
    this.color,
  });
  final IconData icon;

  /// Read aloud, and shown on a long press.
  final String label;
  final VoidCallback? onTap;
  final double size;
  final double radius;
  final double iconSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = color ?? c.strong;
    final sheet = _OnSheet.of(context);
    return Tooltip(
      message: label,
      child: GlassBox(
        radius: radius,
        color: sheet ? c.tint : null,
        borderColor: sheet ? Colors.transparent : null,
        child: Semantics(
          button: true,
          enabled: onTap != null,
          child: InkWell(
            onTap: onTap,
            child: SizedBox.square(
              dimension: size,
              child: Icon(icon, size: iconSize, color: onTap == null ? fg.withValues(alpha: 0.35) : fg),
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
      child: GlassBox(
        shape: const StadiumBorder(),
        color: selected ? c.fill : null,
        borderColor: selected ? c.fill : c.choice,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 19, vertical: 8),
              child: Center(
                widthFactor: 1,
                heightFactor: 1,
                child: Text(label, style: nunito(15, 21, 800, selected ? EnkhekhColors.paper : context.colors.ink)),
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
                      color: key == value ? EnkhekhColors.tabOn : Colors.transparent,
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
                                child: Text(label, style: nunito(fontSize, fontSize + 4, 800, key == value ? c.strong : c.ink)),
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
  const IconTile({super.key, required this.icon, this.size = 50});
  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: context.colors.tile, borderRadius: BorderRadius.circular(16)),
        child: Icon(icon, size: size * 0.54, color: context.colors.fill),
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
      decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(16)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          FittedBox(fit: BoxFit.scaleDown, child: Text('$day', style: nunito(daySize, daySize + 6, 800, c.strong))),
          FittedBox(fit: BoxFit.scaleDown, child: Text('$month-р сар', style: nunito(14, 20, 700, c.strong))),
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
              Expanded(child: Text(label, style: nunito(15, 22, 600, context.colors.sub))),
              const SizedBox(width: 14),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: box.maxWidth * (MediaQuery.textScalerOf(context).scale(1) > 1.1 ? 0.6 : 0.67)),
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
                Expanded(
                  // The value moves under the label when both do not fit on one line.
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 10,
                    children: [
                      Text(label, style: nunito(fontSize, 24, color == null ? 700 : 800, color ?? context.colors.ink)),
                      ?trailing,
                    ],
                  ),
                ),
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
          decoration: BoxDecoration(border: Border(top: BorderSide(color: context.colors.track))),
          child: Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: checked && !busy ? EnkhekhColors.good : EnkhekhColors.box,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(width: 2, color: checked ? EnkhekhColors.good : context.colors.field),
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
                    if (note != null) Text(note!, style: nunito(14, 21, 600, context.colors.sub)),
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
          decoration: BoxDecoration(color: _OnSheet.of(context) ? c.tint : c.tile, borderRadius: BorderRadius.circular(12)),
          child: Text('$number', style: nunito(16, 24, 800, c.strong)),
        ),
        const SizedBox(width: 14),
        Expanded(child: Text(text, style: nunito(16, 24, 600))),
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
      child: Semantics(liveRegion: true, child: Text(message!, style: nunito(15, 22, 700, _OnSheet.of(context) ? EnkhekhColors.dangerText : EnkhekhColors.dangerOnGlass))),
    );
  }
}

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
    this.radius = 16,
    this.fillColor = EnkhekhColors.input,
    this.scrollPadding = const EdgeInsets.all(20),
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
  final double radius;
  final Color fillColor;

  /// What stays visible around the field when the keyboard opens.
  final EdgeInsets scrollPadding;

  @override
  Widget build(BuildContext context) {
    final bad = invalid || (error != null && error!.isNotEmpty);
    final multi = maxLines > 1;
    OutlineInputBorder border(Color color, double width) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: BorderSide(color: color, width: width));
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
            scrollPadding: scrollPadding,
            autofillHints: autofillHints,
            textAlignVertical: multi ? TextAlignVertical.top : null,
            minLines: obscure ? 1 : minLines,
            maxLines: obscure ? 1 : maxLines,
            style: multi ? nunito(17, 26, 600) : nunito(18, 27, 700),
            decoration: InputDecoration(
              hintText: multi ? hint : null,
              hintStyle: nunito(17, 26, 600, context.colors.sub),
              // On one line a long hint gets smaller instead of being cut off.
              hint: multi || hint == null
                  ? null
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(hint!, style: nunito(18, 27, 700, context.colors.sub)),
                    ),
              filled: true,
              fillColor: fillColor,
              isDense: true,
              constraints: BoxConstraints(minHeight: height),
              contentPadding: multi
                  ? EdgeInsets.fromLTRB(15, 15, 15, math.max(15, height - 26 * minLines - 15))
                  : EdgeInsets.symmetric(horizontal: 15, vertical: (height - 27) / 2),
              suffixIcon: suffix,
              suffixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              enabledBorder: border(bad ? EnkhekhColors.danger : context.colors.field, 1.5),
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
        color: c.tint,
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
    backgroundColor: Colors.transparent,
    barrierColor: context.colors.barrier,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: _sheetRadius),
    builder: (ctx) {
      final c = ctx.colors;
      final keyboard = MediaQuery.viewInsetsOf(ctx).bottom;
      final safe = MediaQuery.viewPaddingOf(ctx);
      return _OnSheet(
        // The top edge is a strip of the lighter color behind the pop-up.
        child: Container(
          padding: const EdgeInsets.only(top: GlassBox.border),
          color: c.sheetEdge,
          child: DecoratedBox(
            decoration: BoxDecoration(gradient: c.sheetGradient, borderRadius: _sheetRadius),
            child: Material(
              type: MaterialType.transparency,
              child: Padding(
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
                                color: c.ink,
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
              ),
            ),
          ),
        ),
      );
    },
  );
}

const _sheetRadius = BorderRadius.vertical(top: Radius.circular(28));

void toast(BuildContext context, String message, {bool error = false}) =>
    toastOn(ScaffoldMessenger.of(context), message, error: error);

void toastOn(ScaffoldMessengerState messenger, String message, {bool error = false}) {
  messenger.showSnackBar(SnackBar(content: Text(message), backgroundColor: error ? EnkhekhColors.dangerText : null));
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
