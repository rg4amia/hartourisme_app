import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/credential_rules.dart';
import 'auth_form.dart';
import 'form_controllers.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _controller = Get.find<VerifyEmailController>();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    _controller.failure.value = null;
    if (!_form.currentState!.validate()) return;
    if (await _controller.submit(_code.text) && mounted) Get.back<void>();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthFormPage(
      title: l10n.verifyTitle,
      formKey: _form,
      children: [
        Text(l10n.verifyBody(_controller.email)),
        AppTextField(
          key: const Key('code'),
          label: l10n.verifyCode,
          controller: _code,
          rule: CredentialRules.code,
          form: _controller,
          serverField: 'code',
          keyboardType: TextInputType.number,
          autofillHints: const [AutofillHints.oneTimeCode],
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(6),
          ],
          onSubmitted: _submit,
        ),
        FormFailure(_controller),
        Obx(
          () => _controller.resent.value
              ? Notice(l10n.verifyResent, isError: false)
              : const SizedBox.shrink(),
        ),
        Obx(
          () => SubmitButton(
            label: l10n.verifySubmit,
            busy: _controller.busy.value,
            onPressed: _submit,
          ),
        ),
        Obx(() {
          final seconds = _controller.secondsLeft.value;
          return TextButton(
            onPressed: seconds > 0 || _controller.busy.value
                ? null
                : _controller.resend,
            child: Text(
              seconds > 0 ? l10n.verifyResendIn(seconds) : l10n.verifyResend,
            ),
          );
        }),
        TextButton(
          onPressed: () => Get.back<void>(),
          child: Text(l10n.verifyLater),
        ),
      ],
    );
  }
}
