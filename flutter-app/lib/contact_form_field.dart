import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'registration_draft.dart';

/// Choix « e-mail ou téléphone » suivi du champ de saisie correspondant.
class ContactFormField extends StatelessWidget {
  const ContactFormField({
    super.key,
    required this.controller,
  });

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: controller,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          // Une adresse e-mail s'écrit toujours de gauche à droite, même en arabe.
          textDirection: TextDirection.ltr,
          decoration: InputDecoration(
            labelText: l10n.emailLabel,
          ),
          validator: (value) => isValidContact(ContactType.email, value ?? '')
              ? null : l10n.emailError,
        ),
      ],
    );
  }
}
