import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/utils/integer_extension.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:splice_ui/extensions.dart';
import 'package:splice_ui/splice_ui.dart';

/// Minutes and seconds, up to 59:59, or no set end: a null duration. When not
/// [canBeEndless], it is an interval, which can be zero.
class DurationPicker extends StatefulWidget {
  const DurationPicker({
    required this.tone,
    required this.initialDuration,
    required this.onChanged,
    this.canBeEndless = true,
    super.key,
  });

  final Tone tone;
  final Duration? initialDuration;
  final ValueChanged<Duration?> onChanged;
  final bool canBeEndless;

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  /// Kept while there is no set end, to come back to.
  late Duration _duration = widget.initialDuration ?? 5.s;
  late bool _indeterminate = widget.initialDuration == null;

  final _minutesController = TextEditingController();
  final _secondsController = TextEditingController();

  final _minutesFocus = FocusNode();
  final _secondsFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _syncControllers();
    _minutesFocus.addListener(_handleBlur);
    _secondsFocus.addListener(_handleBlur);
  }

  @override
  void dispose() {
    _minutesController.dispose();
    _secondsController.dispose();
    _minutesFocus.dispose();
    _secondsFocus.dispose();
    super.dispose();
  }

  void _handleBlur() {
    if (!_minutesFocus.hasFocus && !_secondsFocus.hasFocus) _syncControllers();
  }

  void _syncControllers() {
    String twoDigits(int value) => value.toString().padLeft(2, '0');
    _minutesController.text = twoDigits(_duration.inMinutes);
    _secondsController.text = twoDigits(_duration.inSeconds % 60);
  }

  void _setDuration(Duration duration) {
    final seconds = duration.inSeconds.clamp(
      widget.canBeEndless ? 1 : 0,
      59 * 60 + 59,
    );
    setState(() => _duration = seconds.s);
    widget.onChanged(_duration);
  }

  void _step(int seconds) {
    _setDuration(_duration + seconds.s);
    _syncControllers();
  }

  void _handleTyped(_) {
    final minutes = int.tryParse(_minutesController.text) ?? 0;
    final seconds = int.tryParse(_secondsController.text) ?? 0;
    _setDuration(minutes.clamp(0, 59).m + seconds.clamp(0, 59).s);
  }

  void _toggleIndeterminate() {
    setState(() => _indeterminate = !_indeterminate);
    widget.onChanged(_indeterminate ? null : _duration);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final DesignTokens(:typography, :durations) = context.tokens;
    final tone = widget.tone;

    return Row(
      mainAxisAlignment: .spaceBetween,
      spacing: 4,
      children: [
        IgnorePointer(
          ignoring: _indeterminate,
          child: ExcludeFocus(
            excluding: _indeterminate,
            child: AnimatedOpacity(
              duration: durations.short,
              opacity: _indeterminate ? .3 : 1,
              child: Row(
                children: [
                  Button.icon(
                    size: .sm,
                    icon: Icons.remove,
                    tooltip: l10n.decrease,
                    tone: tone,
                    onPressed: () => _step(-10),
                  ),
                  _NumberBox(
                    label: l10n.minutes,
                    controller: _minutesController,
                    focusNode: _minutesFocus,
                    tone: tone,
                    hidden: _indeterminate,
                    onChanged: _handleTyped,
                  ),
                  Padding(
                    padding: const .fromLTRB(1, 0, 1, 3),
                    child: Text(
                      ':',
                      style: typography.md.bold.c(tone.content),
                    ),
                  ),
                  _NumberBox(
                    label: l10n.seconds,
                    controller: _secondsController,
                    focusNode: _secondsFocus,
                    tone: tone,
                    hidden: _indeterminate,
                    onChanged: _handleTyped,
                  ),
                  Button.icon(
                    size: .sm,
                    icon: Icons.add,
                    tooltip: l10n.increase,
                    tone: tone,
                    onPressed: () => _step(10),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (widget.canBeEndless)
          Button.icon(
            size: .sm,
            type: _indeterminate ? .outlined : .flat,
            icon: Icons.all_inclusive,
            tooltip: l10n.indeterminate,
            tone: tone,
            onPressed: _toggleIndeterminate,
          ),
      ],
    );
  }
}

class _NumberBox extends StatelessWidget {
  const _NumberBox({
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.tone,
    required this.hidden,
    required this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final Tone tone;
  final bool hidden;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final DesignTokens(:typography, :radii, :durations) = context.tokens;
    return Container(
      decoration: ShapeDecoration(shape: radii.sm.shape(), color: tone.tint),
      width: 30,
      height: 24,
      alignment: .center,
      child: AnimatedOpacity(
        duration: durations.short,
        opacity: hidden ? 0 : 1,
        child: Semantics(
          label: label,
          child: TextField(
            focusNode: focusNode,
            controller: controller,
            onChanged: onChanged,
            keyboardType: .number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(2),
            ],
            textAlign: .center,
            style: typography.md.bold.tabularFigures.c(tone.content),
            decoration: const InputDecoration(
              border: .none,
              contentPadding: .zero,
              isCollapsed: true,
            ),
          ),
        ),
      ),
    );
  }
}
