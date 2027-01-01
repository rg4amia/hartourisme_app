import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../core/error/failure.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/failure_text.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_controller.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/credential_rules.dart';

/// Mise en page commune aux écrans de compte.
class AuthFormPage extends StatelessWidget {
  const AuthFormPage({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Form(
            key: formKey,
            child: AutofillGroup(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  0,
                  Space.lg,
                  Space.lg,
                ),
                children: [
                  Text(title, style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: Space.lg),
                  for (final child in children) ...[
                    child,
                    const SizedBox(height: Space.md),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Message général. Les erreurs de champ s'affichent sous leur champ.
class FormFailure extends StatelessWidget {
  const FormFailure(this.controller, {super.key});
  final SubmitController controller;

  @override
  Widget build(BuildContext context) => Obx(() {
    final failure = controller.failure.value;
    final isShownByField =
        failure is ValidationFailure && failure.fields.isNotEmpty;
    return failure == null || isShownByField
        ? const SizedBox.shrink()
        : Notice(failureText(AppLocalizations.of(context), failure));
  });
}

class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.rule,
    required this.form,
    required this.serverField,
    this.helper,
    this.obscure = false,
    this.maxLines = 1,
    this.keyboardType,
    this.autofillHints,
    this.inputFormatters,
    this.capitalization = TextCapitalization.none,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final FieldError? Function(String value) rule;
  final SubmitController form;

  /// Nom du champ dans les erreurs de l'API.
  final String serverField;
  final String? helper;
  final bool obscure;
  final int maxLines;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final TextCapitalization capitalization;

  /// Présent sur le dernier champ seulement.
  final VoidCallback? onSubmitted;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Obx(
      () => TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        maxLines: widget.maxLines,
        autocorrect: false,
        enableSuggestions: !widget.obscure,
        keyboardType: widget.keyboardType,
        autofillHints: widget.autofillHints,
        inputFormatters: widget.inputFormatters,
        textCapitalization: widget.capitalization,
        textInputAction: widget.maxLines > 1
            ? TextInputAction.newline
            : widget.onSubmitted == null
            ? TextInputAction.next
            : TextInputAction.done,
        onFieldSubmitted: (_) => widget.onSubmitted?.call(),
        validator: (value) => switch (widget.rule(value ?? '')) {
          null => null,
          FieldError.required => l10n.fieldRequired,
          FieldError.invalidEmail => l10n.emailInvalid,
          FieldError.shortPassword => l10n.passwordTooShort,
          FieldError.invalidCode => l10n.codeInvalid,
          FieldError.shortDescription => l10n.descriptionTooShort,
        },
        // Une erreur du serveur disparaît dès que l'on corrige.
        onChanged: (_) => widget.form.failure.value = null,
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          // Pas `forceErrorText` : il bloquerait un nouvel essai à l'identique.
          errorText: widget.form.serverError(widget.serverField),
          suffixIcon: widget.obscure
              ? IconButton(
                  tooltip: _hidden ? l10n.showPassword : l10n.hidePassword,
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () => setState(() => _hidden = !_hidden),
                )
              : null,
        ),
      ),
    );
  }
}
