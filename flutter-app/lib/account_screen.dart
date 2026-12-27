import 'package:material_ui/material_ui.dart';

import 'consent_screen.dart';
import 'contact_form_field.dart';
import 'l10n/app_localizations.dart';
import 'registration_draft.dart';
import 'screen_frame.dart';

/// E02, première partie : date de naissance, pseudo, mot de passe, contact. Rien n'est envoyé au serveur.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, required this.languageCode});

  final String languageCode;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _formKey = GlobalKey<FormState>();
  final _pseudonym = TextEditingController();
  final _password = TextEditingController();
  final _contact = TextEditingController();

  int? _month;
  int? _year;
  bool _hidePassword = true;

  late final List<int> _years = [
    for (var y = DateTime.now().year; y >= DateTime.now().year - 30; y--) y,
  ];

  @override
  void dispose() {
    _pseudonym.dispose();
    _password.dispose();
    _contact.dispose();
    super.dispose();
  }

  int? get _age {
    final month = _month;
    final year = _year;
    if (month == null || year == null) {
      return null;
    }
    return ageAt(year, month, DateTime.now());
  }

  void _continue() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final age = _age;
    if (age == null || !isEligibleAge(age)) {
      return;
    }
    final draft = RegistrationDraft(languageCode: widget.languageCode)
      ..pseudonym = _pseudonym.text.trim()
      ..password = _password.text
      ..birthMonth = _month
      ..birthYear = _year
      ..contact = _contact.text;
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ConsentScreen(draft: draft)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final age = _age;
    final ageBlocked = age != null && !isEligibleAge(age);

    return ScreenFrame(
      title: l10n.accountTitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.accountIntro, style: theme.textTheme.bodyLarge),
            const SizedBox(height: 24),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _month,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.birthMonthLabel),
                    items: [
                      for (var m = 1; m <= 12; m++)
                        DropdownMenuItem(
                          value: m,
                          child: Text(m.toString().padLeft(2, '0')),
                        ),
                    ],
                    onChanged: (value) => setState(() => _month = value),
                    validator: (value) => value == null ? l10n.fieldRequired : null,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    initialValue: _year,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.birthYearLabel),
                    items: [
                      for (final y in _years)
                        DropdownMenuItem(value: y, child: Text('$y')),
                    ],
                    onChanged: (value) => setState(() => _year = value),
                    validator: (value) => value == null ? l10n.fieldRequired : null,
                  ),
                ),
              ],
            ),
            if (ageBlocked)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  l10n.ageNotEligible,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.colorScheme.error),
                ),
              ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _pseudonym,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l10n.pseudonymLabel,
                helperText: l10n.pseudonymHelper,
                helperMaxLines: 2,
              ),
              validator: (value) =>
                  isValidPseudonym(value ?? '') ? null : l10n.pseudonymError,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _password,
              obscureText: _hidePassword,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: l10n.passwordLabel,
                helperText: l10n.passwordHelper,
                suffixIcon: IconButton(
                  tooltip: _hidePassword ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(
                    _hidePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _hidePassword = !_hidePassword),
                ),
              ),
              validator: (value) =>
                  isValidPassword(value ?? '') ? null : l10n.passwordError,
            ),
            const SizedBox(height: 28),
            Text(l10n.contactSectionTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: 12),
            ContactFormField(
              controller: _contact,
            ),
            const SizedBox(height: 32),
            FilledButton(
              onPressed: ageBlocked ? null : _continue,
              child: Text(l10n.continueButton),
            ),
          ],
        ),
      ),
    );
  }
}
