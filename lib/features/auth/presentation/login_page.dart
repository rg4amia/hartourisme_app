import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/routing/routes.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/credential_rules.dart';
import 'auth_form.dart';
import 'form_controllers.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _controller = Get.find<LoginController>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _controller.failure.value = null;
    if (!_form.currentState!.validate()) return;
    final user = await _controller.submit(
      email: _email.text,
      password: _password.text,
    );
    if (user == null || !mounted) return;
    TextInput.finishAutofillContext();
    user.emailVerified ? Get.back<void>() : Get.offNamed(Routes.verifyEmail);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthFormPage(
      title: l10n.login,
      formKey: _form,
      children: [
        AppTextField(
          key: const Key('email'),
          label: l10n.email,
          controller: _email,
          rule: CredentialRules.email,
          form: _controller,
          serverField: 'email',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username],
        ),
        AppTextField(
          key: const Key('password'),
          label: l10n.password,
          controller: _password,
          rule: CredentialRules.required,
          form: _controller,
          serverField: 'password',
          obscure: true,
          autofillHints: const [AutofillHints.password],
          onSubmitted: _submit,
        ),
        FormFailure(_controller),
        Obx(
          () => SubmitButton(
            label: l10n.login,
            busy: _controller.busy.value,
            onPressed: _submit,
          ),
        ),
        TextButton(
          onPressed: () => Get.toNamed(Routes.forgotPassword),
          child: Text(l10n.forgotPassword),
        ),
        OutlinedButton(
          onPressed: () => Get.offNamed(Routes.register),
          child: Text(l10n.register),
        ),
      ],
    );
  }
}
