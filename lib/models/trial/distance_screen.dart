import 'package:evostream/components/discard_guard.dart';
import 'package:evostream/data/app_data.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/trial/trial_distance.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

/// Edits [distance], or a new one without it. Pops with the id of the saved
/// distance.
class DistanceScreen extends StatefulWidget {
  const DistanceScreen({this.distance, super.key});

  final TrialDistance? distance;

  @override
  State<DistanceScreen> createState() => _DistanceScreenState();
}

class _DistanceScreenState extends State<DistanceScreen> {
  late String _name;
  late String _description;
  late int? _meters;

  late int _savedId;

  bool _changed = false;

  Future<void> _save() async {
    _savedId = await context.data.distances.save(
      TrialDistance(
        id: widget.distance?.id,
        name: _name,
        description: _description,
        meters: _meters,
        archived: widget.distance?.archived ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final distance = widget.distance;
    return DiscardGuard(
      hasChanges: _changed,
      child: Scaffold(
        body: AppPage.fixed(
          title: distance == null ? l10n.newDistance : l10n.editDistance,
          body: SafeArea(
            top: false,
            child: SubmitForm(
              onChanged: () => setState(() => _changed = true),
              onSubmit: _save,
              onSucceeded: () => Navigator.of(context).pop(_savedId),
              feedbackDuration: .zero,
              child: Column(
                spacing: 16,
                children: [
                  TextInputField(
                    label: l10n.name,
                    initialValue: distance?.name,
                    textCapitalization: .sentences,
                    validator: FieldValidators.required(),
                    onSaved: (name) => _name = name!.trim(),
                  ),
                  NumberField(
                    label: l10n.length,
                    unit: 'm',
                    min: 1,
                    step: 50,
                    initialValue: distance?.meters,
                    onSaved: (meters) => _meters = meters?.toInt(),
                  ),
                  TextInputField.multiline(
                    label: l10n.distanceDescription,
                    initialValue: distance?.description,
                    onSaved: (text) => _description = text!.trim(),
                  ),
                  Align(
                    alignment: .centerRight,
                    child: SubmitButton(label: l10n.save),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
