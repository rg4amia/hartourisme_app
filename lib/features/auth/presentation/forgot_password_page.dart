import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/credential_rules.dart';
import 'auth_form.dart';
import 'form_controllers.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _controller = Get.find<ForgotPasswordController>();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _controller.failure.value = null;
    if (_form.currentState!.validate()) await _controller.submit(_email.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthFormPage(
      title: l10n.forgotTitle,
      formKey: _form,
      children: [
        Text(l10n.forgotBody),
        AppTextField(
          key: const Key('email'),
          label: l10n.email,
          controller: _email,
          rule: CredentialRules.email,
          form: _controller,
          serverField: 'email',
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.username],
          onSubmitted: _submit,
        ),
        FormFailure(_controller),
        Obx(
          () => _controller.sent.value
              ? Notice(l10n.forgotSent, isError: false)
              : SubmitButton(
                  label: l10n.forgotSend,
                  busy: _controller.busy.value,
                  onPressed: _submit,
                ),
        ),
      ],
    );
  }
}
