import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum GameButtonVariant { gold, green, blue, red, neutral }

/// Chunky glossy game button with a solid bottom "lip" shadow, matching the
/// final design (gold primary CTA, green success, blue secondary).
class GameButton extends StatefulWidget {
  const GameButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = GameButtonVariant.gold,
    this.icon,
    this.leading,
    this.trailingIcon,
    this.large = false,
    this.expand = true,
    this.busy = false,
  });

  final String label;

  /// null => disabled (greyed, not tappable).
  final VoidCallback? onPressed;
  final GameButtonVariant variant;
  final IconData? icon;
  final Widget? leading;
  final IconData? trailingIcon;
  final bool large;
  final bool expand;
  final bool busy;

  @override
  State<GameButton> createState() => _GameButtonState();
}

class _GameButtonState extends State<GameButton> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.busy;

  @override
  Widget build(BuildContext context) {
    final b = context.brand;
    late Color top, bottom, lip, fg;
    switch (widget.variant) {
      case GameButtonVariant.gold:
        top = b.gold;
        bottom = b.orange;
        lip = b.goldDark;
        fg = b.textDark;
      case GameButtonVariant.green:
        top = b.green;
        bottom = b.greenDark;
        lip = Color.lerp(b.greenDark, Colors.black, 0.25)!;
        fg = Colors.white;
      case GameButtonVariant.blue:
        top = b.blue;
        bottom = b.blueDark;
        lip = Color.lerp(b.blueDark, Colors.black, 0.3)!;
        fg = Colors.white;
      case GameButtonVariant.red:
        top = b.red;
        bottom = Color.lerp(b.red, Colors.black, 0.2)!;
        lip = Color.lerp(b.red, Colors.black, 0.4)!;
        fg = Colors.white;
      case GameButtonVariant.neutral:
        top = Colors.white;
        bottom = const Color(0xFFE9EEF5);
        lip = const Color(0xFFB8C2D3);
        fg = b.navy;
    }
    if (!_enabled && !widget.busy) {
      top = const Color(0xFFCCD2DB);
      bottom = const Color(0xFFB3BAC5);
      lip = const Color(0xFF8E96A3);
      fg = const Color(0xFF59616E);
    }
    final lipHeight = widget.large ? 6.0 : 5.0;
    final offset = _pressed ? lipHeight - 1 : 0.0;
    final fontSize = widget.large ? 20.0 : 16.0;
    final vPad = widget.large ? 14.0 : 11.0;

    final content = Row(
      mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (widget.busy)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
            ),
          )
        else if (widget.leading != null)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: widget.leading,
          )
        else if (widget.icon != null)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Icon(widget.icon, color: fg, size: fontSize + 6),
          ),
        Flexible(
          child: Text(
            widget.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: fg,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              height: 1.15,
              shadows: fg == Colors.white
                  ? const [Shadow(color: Colors.black26, offset: Offset(0, 1))]
                  : null,
            ),
          ),
        ),
        if (widget.trailingIcon != null)
          Padding(
            padding: const EdgeInsets.only(left: 6),
            child: Icon(widget.trailingIcon, color: fg, size: fontSize + 6),
          ),
      ],
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: _enabled ? (_) => setState(() => _pressed = true) : null,
        onTapCancel: _enabled ? () => setState(() => _pressed = false) : null,
        onTapUp: _enabled ? (_) => setState(() => _pressed = false) : null,
        onTap: _enabled ? widget.onPressed : null,
        child: Padding(
          padding: EdgeInsets.only(top: offset),
          child: Container(
            constraints: BoxConstraints(minHeight: widget.large ? 56 : 46),
            decoration: BoxDecoration(
              color: lip,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 6,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            padding: EdgeInsets.only(bottom: lipHeight - offset),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: vPad),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color.lerp(top, Colors.white, 0.25)!, top, bottom],
                  stops: const [0, 0.45, 1],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
