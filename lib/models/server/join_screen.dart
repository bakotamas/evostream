import 'package:evostream/data/app_data.dart';
import 'package:evostream/data/data_host.dart';
import 'package:evostream/data/sync/server_client.dart';
import 'package:evostream/l10n/app_localizations.dart';
import 'package:evostream/models/server/scan_screen.dart';
import 'package:evostream/models/server/server_labels.dart';
import 'package:flutter/material.dart';
import 'package:splice_ui/splice_ui.dart';

/// Opens the page to join a team, or to log in [again] to the one the app
/// already uses.
Future<void> openJoinScreen(BuildContext context, {bool again = false}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (context) => JoinScreen(again: again)),
  );
}

class JoinScreen extends StatefulWidget {
  const JoinScreen({this.again = false, super.key});

  final bool again;

  @override
  State<JoinScreen> createState() => _JoinScreenState();
}

class _JoinScreenState extends State<JoinScreen> {
  final _server = TextEditingController();
  final _code = TextEditingController();
  bool _hasCode = false;
  String _username = '';
  String _password = '';

  @override
  void initState() {
    super.initState();
    if (!widget.again) return;
    final sync = context.data.sync!;
    _server.text = '${sync.client.server}';
    _username = sync.user.username;
  }

  @override
  void dispose() {
    _server.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    final text = await Navigator.of(context).push(
      MaterialPageRoute<String>(builder: (context) => const ScanScreen()),
    );
    if (text != null && mounted) _readLink(text);
  }

  /// Puts the parts of a scanned or pasted invite in their fields.
  void _readLink(String text) {
    final link = parseServerLink(text);
    if (link == null) return;
    setState(() {
      _server.text = '${link.server}';
      if (link.code case final code?) {
        _code.text = code;
        _hasCode = true;
      }
    });
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final host = context.dataHost;
    final signIn = await host.signIn(
      server: parseServerLink(_server.text)!.server,
      code: _hasCode ? _code.text : null,
      username: _username,
      password: _password,
    );
    if (!widget.again) {
      return host.connect(signIn, keepApart: await _keepApart(l10n, signIn));
    }
    if (signIn.user.profileId != host.data.sync!.user.profileId) {
      await host.cancel(signIn.client);
      throw _Refused(l10n.errorOtherPerson);
    }
    await host.reconnect(signIn);
  }

  /// Whether to keep what is on the device out of the team. An athlete cannot
  /// upload it.
  Future<bool> _keepApart(AppLocalizations l10n, SignIn signIn) async {
    final isCoach = signIn.user.isCoach;
    if (!mounted) return true;
    if (await context.data.store.isEmpty) return false;
    if (!mounted) return true;
    final keepApart =
        await DialogBuilder(
          title: isCoach ? l10n.uploadDataTitle : l10n.dataKeptApartTitle,
          message: isCoach ? l10n.uploadDataMessage : l10n.dataKeptApartMessage,
          // The invite is used up by now, there is no way back.
          dismissibleOnTapOutside: false,
        ).show<bool>(
          context,
          actions: [
            if (isCoach) ...[
              DialogAction(label: l10n.keepApart, onPressed: () => true),
              DialogAction(
                label: l10n.upload,
                type: .filled,
                onPressed: () => false,
              ),
            ] else
              DialogAction(
                label: l10n.gotIt,
                type: .filled,
                onPressed: () => true,
              ),
          ],
        );
    return keepApart!;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: AppPage.fixed(
        title: widget.again ? l10n.logInAgain : l10n.joinTeam,
        body: SafeArea(
          top: false,
          child: SubmitForm(
            onSubmit: _submit,
            // The app starts over with the data of the team.
            feedbackDuration: .zero,
            errorMessage: (error) =>
                error is _Refused ? error.message : l10n.serverError(error),
            child: Column(
              crossAxisAlignment: .stretch,
              spacing: 16,
              children: [
                if (!widget.again && ScanScreen.isSupported)
                  Button.tonal(
                    label: l10n.scanInvite,
                    icon: Icons.qr_code_scanner,
                    onPressed: _scan,
                  ),
                TextInputField(
                  label: l10n.serverAddress,
                  hint: 'https://…',
                  controller: _server,
                  enabled: !widget.again,
                  keyboardType: .url,
                  autocorrect: false,
                  onChanged: (text) {
                    if (parseServerLink(text)?.code != null) _readLink(text);
                  },
                  validator: (text) => parseServerLink(text ?? '') == null
                      ? l10n.serverAddressInvalid
                      : null,
                ),
                SegmentedField<bool>(
                  key: ValueKey(_hasCode),
                  choices: [
                    Choice(false, l10n.haveAccount),
                    Choice(true, l10n.haveCode),
                  ],
                  initialValue: _hasCode,
                  onChanged: (value) => setState(() => _hasCode = value!),
                ),
                if (_hasCode)
                  TextInputField(
                    label: l10n.inviteCode,
                    controller: _code,
                    textCapitalization: .characters,
                    autocorrect: false,
                    validator: FieldValidators.required(),
                  ),
                TextInputField(
                  label: _hasCode ? l10n.chooseUsername : l10n.username,
                  initialValue: _username,
                  autocorrect: false,
                  autofillHints: const [AutofillHints.username],
                  validator: FieldValidators.required(),
                  onSaved: (name) => _username = name!.trim(),
                ),
                TextInputField.password(
                  label: _hasCode ? l10n.choosePassword : l10n.password,
                  helper: _hasCode ? l10n.passwordHelper : null,
                  validator: FieldValidators.required(),
                  onSaved: (password) => _password = password!,
                ),
                if (!_hasCode)
                  Text(
                    l10n.forgottenPassword,
                    style: context.tokens.typography.sm.copyWith(
                      color: context.tokens.colors.onSurfaceMuted,
                    ),
                  ),
                Align(
                  alignment: .centerRight,
                  child: SubmitButton(
                    label: widget.again ? l10n.logIn : l10n.join,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A login that worked, but the app has no use for.
class _Refused implements Exception {
  const _Refused(this.message);

  final String message;
}
