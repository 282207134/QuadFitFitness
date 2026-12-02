import 'package:flutter/material.dart';

const canvas = Color(0xff22252f);
const panel = Color(0xff363944);
const elevated = Color(0xff282b36);
const stroke = Color(0xff4c5060);
const cyan = Color(0xff00b5ee);
const muted = Color(0xffcecece);
const quiet = Color(0xff9da0ac);
const gutters = EdgeInsets.symmetric(horizontal: 24);
const cardRadius = BorderRadius.all(Radius.circular(12));

TextStyle type(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Colors.white,
  double height = 1.36,
}) =>
    TextStyle(fontSize: size, fontWeight: weight, color: color, height: height);

Widget gap(double h) => SizedBox(height: h);

class Picture extends StatelessWidget {
  const Picture(
    this.name, {
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
  });
  final String name;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$name.webp',
    fit: fit,
    width: width,
    height: height,
    alignment: alignment,
    excludeFromSemantics: true,
  );
}

class Shade extends StatelessWidget {
  const Shade({
    super.key,
    this.colors = const [Colors.transparent, Color(0xbb000000)],
    this.stops,
    this.begin = Alignment.topCenter,
    this.end = Alignment.bottomCenter,
  });
  final List<Color> colors;
  final List<double>? stops;
  final Alignment begin;
  final Alignment end;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: colors,
          stops: stops,
          begin: begin,
          end: end,
        ),
      ),
      child: const SizedBox.expand(),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.onPressed, {
    super.key,
    this.outline = false,
    this.compact = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final bool outline, compact;

  @override
  Widget build(BuildContext context) {
    final style = ButtonStyle(
      elevation: const WidgetStatePropertyAll(0),
      minimumSize: WidgetStatePropertyAll(Size.fromHeight(compact ? 34 : 48)),
      tapTargetSize: compact ? MaterialTapTargetSize.shrinkWrap : null,
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: cardRadius),
      ),
      textStyle: WidgetStatePropertyAll(
        type(13, weight: FontWeight.w700).copyWith(letterSpacing: .15),
      ),
      foregroundColor: WidgetStatePropertyAll(outline ? cyan : Colors.white),
      backgroundColor: WidgetStatePropertyAll(
        outline ? Colors.transparent : cyan,
      ),
      side: outline
          ? const WidgetStatePropertyAll(BorderSide(color: cyan))
          : null,
    );
    return outline
        ? OutlinedButton(onPressed: onPressed, style: style, child: Text(label))
        : FilledButton(onPressed: onPressed, style: style, child: Text(label));
  }
}

class ToolBar extends StatelessWidget {
  const ToolBar({
    super.key,
    this.title = '',
    this.leading,
    this.onBack,
    this.trailing,
    this.centered = false,
  });
  final String title;
  final IconData? leading;
  final VoidCallback? onBack;
  final Widget? trailing;
  final bool centered;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (centered) Text(title, style: type(16, weight: FontWeight.w700)),
          Row(
            children: [
              if (leading != null)
                IconButton(
                  icon: Icon(leading, size: 24),
                  tooltip: leading == Icons.close ? 'Close' : 'Back',
                  onPressed: onBack ?? () => Navigator.maybePop(context),
                ),
              if (!centered)
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: type(16, weight: FontWeight.w700),
                  ),
                ),
              if (centered) const Spacer(),
              ?trailing,
            ],
          ),
        ],
      ),
    ),
  );
}

class Screen extends StatelessWidget {
  const Screen({
    super.key,
    this.toolbar,
    required this.child,
    this.footer,
    this.padding = gutters,
    this.scroll = true,
  });
  final Widget? toolbar;
  final Widget child;
  final Widget? footer;
  final EdgeInsets padding;
  final bool scroll;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          ?toolbar,
          Expanded(
            child: scroll
                ? SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: padding,
                    child: child,
                  )
                : Padding(padding: padding, child: child),
          ),
          if (footer != null)
            SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: footer!,
            )
          else
            gap(MediaQuery.paddingOf(context).bottom),
        ],
      ),
    ),
  );
}

class Heading extends StatelessWidget {
  const Heading(
    this.title,
    this.subtitle, {
    super.key,
    this.align = TextAlign.start,
  });
  final String title;
  final String subtitle;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: align == TextAlign.center
        ? CrossAxisAlignment.center
        : CrossAxisAlignment.start,
    children: [
      Text(
        title,
        textAlign: align,
        style: type(24, weight: FontWeight.w700),
      ),
      gap(4),
      Text(
        subtitle,
        textAlign: align,
        style: type(14, color: muted),
      ),
    ],
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.label, {super.key, this.action, this.onTap});
  final String label;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(label, style: type(16, weight: FontWeight.w700)),
      ),
      if (action != null)
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Text(action!, style: type(12, color: cyan)),
          ),
        ),
    ],
  );
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.color = panel,
    this.border,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });
  final Widget child;
  final Color color;
  final Color? border;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: cardRadius,
      side: border == null ? BorderSide.none : BorderSide(color: border!),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: padding, child: child),
    ),
  );
}

class LabelField extends StatefulWidget {
  const LabelField(
    this.label,
    this.icon, {
    super.key,
    this.controller,
    this.keyboard,
    this.password = false,
    this.validator,
    this.onChanged,
    this.onSubmitted,
    this.compact = false,
  });
  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final TextInputType? keyboard;
  final bool password, compact;
  final String? Function(String?)? validator;
  final ValueChanged<String>? onChanged, onSubmitted;

  @override
  State<LabelField> createState() => _LabelFieldState();
}

class _LabelFieldState extends State<LabelField> {
  bool reveal = false;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controller,
    validator: widget.validator,
    keyboardType: widget.keyboard,
    obscureText: widget.password && !reveal,
    autocorrect: !widget.password,
    onChanged: widget.onChanged,
    onFieldSubmitted: widget.onSubmitted,
    cursorColor: cyan,
    style: type(14),
    decoration: InputDecoration(
      hintText: widget.label,
      hintStyle: type(14, color: muted),
      filled: true,
      fillColor: panel,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      prefixIcon: Icon(
        widget.icon,
        size: widget.compact ? 18 : 20,
        color: muted,
      ),
      suffixIcon: widget.password
          ? IconButton(
              tooltip: reveal ? 'Hide password' : 'Show password',
              onPressed: () => setState(() => reveal = !reveal),
              icon: Icon(
                reveal ? Icons.visibility_off : Icons.visibility,
                size: 20,
                color: muted,
              ),
            )
          : null,
      border: OutlineInputBorder(
        borderRadius: cardRadius,
        borderSide: const BorderSide(color: stroke),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: cardRadius,
        borderSide: const BorderSide(color: stroke),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: cardRadius,
        borderSide: const BorderSide(color: cyan),
      ),
    ),
  );
}

class ChoicePill extends StatelessWidget {
  const ChoicePill(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
    this.filled = true,
  });
  final String label;
  final bool selected, filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected && filled ? cyan : Colors.transparent,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: selected ? cyan : stroke),
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        child: Center(
          child: Text(
            label,
            maxLines: 1,
            style: type(
              12,
              color: selected ? (filled ? Colors.white : cyan) : muted,
            ),
          ),
        ),
      ),
    ),
  );
}

class Sheet extends StatelessWidget {
  const Sheet({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 48,
              height: 4,
              decoration: BoxDecoration(
                color: quiet,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          gap(22),
          child,
        ],
      ),
    ),
  );
}

Future<T?> quadSheet<T>(BuildContext context, Widget child) =>
    showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      backgroundColor: panel,
      constraints: const BoxConstraints(maxWidth: 520),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => child,
    );

class PreviewSheet extends StatelessWidget {
  const PreviewSheet({
    super.key,
    required this.background,
    required this.child,
  });
  final Widget background, child;
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      background,
      const ColoredBox(color: Color(0xa9000000)),
      Align(
        alignment: Alignment.bottomCenter,
        child: Material(
          color: panel,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    ],
  );
}

class ProgressRing extends StatelessWidget {
  const ProgressRing(this.value, {super.key, this.size = 34});
  final int value;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      children: [
        SizedBox.expand(
          child: CircularProgressIndicator(
            value: value / 100,
            strokeWidth: 2.5,
            color: cyan,
            backgroundColor: Colors.white38,
          ),
        ),
        Text('$value%', style: type(size * .25, weight: FontWeight.w700)),
      ],
    ),
  );
}

String minuteClock(int seconds) =>
    '${(seconds ~/ 60).toString().padLeft(2, '0')}:${(seconds % 60).toString().padLeft(2, '0')}';

String compactNumber(double number) => number == number.roundToDouble()
    ? number.toInt().toString()
    : number.toStringAsFixed(1);
