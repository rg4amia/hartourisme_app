import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/credential_rules.dart';
import 'auth_form.dart';
import 'form_controllers.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _controller = Get.find<RegisterController>();

  @override
  void dispose() {
    for (final field in [_firstName, _lastName, _email, _password]) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    _controller.failure.value = null;
    if (!_form.currentState!.validate()) return;
    final user = await _controller.submit(
      firstName: _firstName.text,
      lastName: _lastName.text,
      email: _email.text,
      password: _password.text,
    );
    if (user == null || !mounted) return;
    TextInput.finishAutofillContext();
    Get.offNamed(Routes.verifyEmail);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthFormPage(
      title: l10n.register,
      formKey: _form,
      children: [
        AppTextField(
          key: const Key('firstName'),
          label: l10n.firstName,
          controller: _firstName,
          rule: CredentialRules.required,
          form: _controller,
          serverField: 'first_name',
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.givenName],
        ),
        AppTextField(
          key: const Key('lastName'),
          label: l10n.lastName,
          controller: _lastName,
          rule: CredentialRules.required,
          form: _controller,
          serverField: 'last_name',
          capitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.familyName],
        ),
        AppTextField(
          key: const Key('email'),
          label: l10n.email,
          controller: _email,
          rule: CredentialRules.email,
          form: _controller,
          serverField: 'email',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.newUsername],
        ),
        AppTextField(
          key: const Key('password'),
          label: l10n.password,
          helper: l10n.passwordHelp,
          controller: _password,
          rule: CredentialRules.newPassword,
          form: _controller,
          serverField: 'password',
          obscure: true,
          autofillHints: const [AutofillHints.newPassword],
          onSubmitted: _submit,
        ),
        FormFailure(_controller),
        Obx(
          () => SubmitButton(
            label: l10n.register,
            busy: _controller.busy.value,
            onPressed: _submit,
          ),
        ),
        TextButton(
          onPressed: () => Get.offNamed(Routes.login),
          child: Text(l10n.login),
        ),
      ],
    );
  }
}
