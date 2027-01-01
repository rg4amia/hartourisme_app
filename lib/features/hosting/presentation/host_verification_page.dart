import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/credential_rules.dart';
import '../../auth/presentation/auth_form.dart';
import 'hosting_controllers.dart';

class HostVerificationPage extends StatefulWidget {
  const HostVerificationPage({super.key});

  @override
  State<HostVerificationPage> createState() => _HostVerificationPageState();
}

class _HostVerificationPageState extends State<HostVerificationPage> {
  final _controller = Get.find<HostVerificationController>();
  final _formKey = GlobalKey<FormState>();
  final _number = TextEditingController();
  bool _incomplete = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final hasFiles =
        _controller.idDocument.value != null &&
        _controller.proofOfAddress.value != null;
    setState(() => _incomplete = !hasFiles);
    if (!_formKey.currentState!.validate() || !hasFiles) return;
    final l10n = AppLocalizations.of(context);
    if (await _controller.submit(_number.text) && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.documentsSent)));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_controller.status == 'approved') {
      return Scaffold(
        appBar: AppBar(),
        body: StateMessage(
          icon: Icons.verified_user_outlined,
          title: l10n.identityApproved,
          body: l10n.identityApprovedBody,
        ),
      );
    }
    return AuthFormPage(
      title: l10n.verifyIdentity,
      formKey: _formKey,
      children: [
        Text(l10n.verifyIdentityBody),
        AppTextField(
          key: const Key('government_id_number'),
          label: l10n.idNumber,
          controller: _number,
          rule: (value) => value.trim().isEmpty ? FieldError.required : null,
          form: _controller,
          serverField: 'government_id_number',
        ),
        _DocumentField(l10n.idDocument, _controller.idDocument, _controller),
        _DocumentField(
          l10n.proofOfAddress,
          _controller.proofOfAddress,
          _controller,
        ),
        if (_incomplete) Notice(l10n.documentsMissing, isError: true),
        FormFailure(_controller),
        Obx(
          () => SubmitButton(
            label: l10n.sendDocuments,
            busy: _controller.busy.value,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}

class _DocumentField extends StatelessWidget {
  const _DocumentField(this.label, this.path, this.controller);

  final String label;
  final RxnString path;
  final HostVerificationController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Obx(() {
      final chosen = path.value != null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(chosen ? Icons.check_circle : Icons.badge_outlined),
              const SizedBox(width: Space.sm),
              Expanded(child: Text(label)),
              if (chosen) Text(l10n.photoReady),
            ],
          ),
          Wrap(
            spacing: Space.sm,
            children: [
              TextButton.icon(
                onPressed: () => controller.pick(path, camera: true),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.takePhoto),
              ),
              TextButton.icon(
                onPressed: () => controller.pick(path, camera: false),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.choosePhoto),
              ),
            ],
          ),
        ],
      );
    });
  }
}
