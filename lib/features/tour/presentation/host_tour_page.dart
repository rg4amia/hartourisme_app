import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/load_state.dart';
import '../../../core/widgets/notice.dart';
import '../../../core/widgets/submit_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/domain/credential_rules.dart';
import '../../auth/presentation/auth_form.dart';
import '../domain/tour.dart';
import 'host_tour_controller.dart';
import 'panorama_view.dart';
import 'room_plan.dart';
import 'tour_controller.dart';

class HostTourPage extends GetView<HostTourController> {
  const HostTourPage({super.key});

  Future<void> _open(Widget page) async {
    controller.failure.value = null;
    await Get.to<void>(() => page);
    controller.failure.value = null;
  }

  Future<void> _delete(BuildContext context, TourRoom room) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteRoomTitle(room.name)),
        content: Text(l10n.deleteRoomBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) await controller.delete(room);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.tour)),
      body: SafeArea(
        child: Obx(
          () => switch (controller.rooms.value) {
            Loading() => const Center(child: CircularProgressIndicator()),
            LoadFailed(:final failure) => LoadFailedMessage(
              failure,
              onRetry: controller.load,
            ),
            Loaded(:final value) => _rooms(context, l10n, value),
          },
        ),
      ),
    );
  }

  Widget _rooms(
    BuildContext context,
    AppLocalizations l10n,
    List<TourRoom> rooms,
  ) {
    final busy = controller.busy.value;
    return ListView(
      padding: const EdgeInsets.all(Space.lg),
      children: [
        Text(l10n.tourIntro),
        TextButton.icon(
          onPressed: () => _open(const CaptureGuidePage()),
          icon: const Icon(Icons.help_outline),
          label: Text(l10n.captureGuide),
        ),
        for (final room in rooms)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.panorama_photosphere_outlined),
            title: Text(room.name),
            subtitle: Text(l10n.linkCount(room.links.length)),
            onTap: busy || rooms.length < 2
                ? null
                : () => _open(RoomLinksPage(controller, room.id)),
            trailing: IconButton(
              tooltip: '${l10n.delete} : ${room.name}',
              icon: const Icon(Icons.delete_outline),
              onPressed: busy ? null : () => _delete(context, room),
            ),
          ),
        if (rooms.length > 1) ...[
          Text(l10n.linksHelp),
          const SizedBox(height: Space.sm),
          OutlinedButton.icon(
            onPressed: busy ? null : () => _open(PlanEditorPage(controller)),
            icon: const Icon(Icons.grid_view),
            label: Text(l10n.arrangePlan),
          ),
        ],
        const SizedBox(height: Space.md),
        FormFailure(controller),
        const SizedBox(height: Space.sm),
        FilledButton.icon(
          onPressed: busy || rooms.length >= TourRoom.maxCount
              ? null
              : () => _open(AddRoomPage(controller)),
          icon: const Icon(Icons.add),
          label: Text(l10n.addRoom),
        ),
      ],
    );
  }
}

class CaptureGuidePage extends StatelessWidget {
  const CaptureGuidePage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = [
      l10n.guideCamera,
      l10n.guideTidy,
      l10n.guideCenter,
      l10n.guideLight,
      l10n.guideHide,
      l10n.guideExport,
      l10n.guideReal,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.captureGuide)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Space.lg),
          children: [
            for (final (index, step) in steps.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(child: Text('${index + 1}')),
                title: Text(step),
              ),
          ],
        ),
      ),
    );
  }
}

class AddRoomPage extends StatefulWidget {
  const AddRoomPage(this.controller, {super.key});
  final HostTourController controller;

  @override
  State<AddRoomPage> createState() => _AddRoomPageState();
}

class _AddRoomPageState extends State<AddRoomPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  DateTime _capturedOn = DateUtils.dateOnly(DateTime.now());
  String? _path;
  bool _missing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final path = await widget.controller.pickPanorama();
    if (path == null || !mounted) return;
    widget.controller.failure.value = null;
    setState(() {
      _path = path;
      _missing = false;
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _capturedOn,
      firstDate: DateTime(2015, 1, 2),
      lastDate: DateUtils.dateOnly(DateTime.now()),
    );
    if (picked != null && mounted) setState(() => _capturedOn = picked);
  }

  Future<void> _submit() async {
    final path = _path;
    setState(() => _missing = path == null);
    if (!_formKey.currentState!.validate() || path == null) return;
    final added = await widget.controller.add(
      name: _name.text,
      capturedOn: _capturedOn,
      path: path,
    );
    if (added && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AuthFormPage(
      title: l10n.addRoom,
      formKey: _formKey,
      children: [
        AppTextField(
          key: const Key('name'),
          label: l10n.roomName,
          helper: l10n.roomNameHelp,
          controller: _name,
          rule: (value) => value.trim().isEmpty ? FieldError.required : null,
          form: widget.controller,
          serverField: 'name',
          capitalization: TextCapitalization.sentences,
        ),
        OutlinedButton.icon(
          onPressed: _pickPhoto,
          icon: Icon(_path == null ? Icons.panorama : Icons.check_circle),
          label: Text(_path == null ? l10n.choosePanorama : l10n.photoReady),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.calendar_month_outlined),
          title: Text(l10n.captureDate),
          subtitle: Text(
            MaterialLocalizations.of(context).formatCompactDate(_capturedOn),
          ),
          onTap: _pickDate,
        ),
        if (_missing) Notice(l10n.panoramaMissing, isError: true),
        // Le message du serveur dit pourquoi la photo est refusée.
        Obx(
          () => switch (widget.controller.serverError('panorama')) {
            final message? => Notice(message, isError: true),
            null => FormFailure(widget.controller),
          },
        ),
        Obx(
          () => SubmitButton(
            label: l10n.sendRoom,
            busy: widget.controller.busy.value,
            onPressed: _submit,
          ),
        ),
      ],
    );
  }
}

/// Touchez une porte dans la photo, puis choisissez la pièce où elle mène.
class RoomLinksPage extends StatefulWidget {
  const RoomLinksPage(this.controller, this.roomId, {super.key});
  final HostTourController controller;
  final String roomId;

  @override
  State<RoomLinksPage> createState() => _RoomLinksPageState();
}

class _RoomLinksPageState extends State<RoomLinksPage> {
  late final _image = RoomImageController(widget.controller.viewer);

  TourRoom get _room =>
      widget.controller.current.firstWhere((room) => room.id == widget.roomId);

  @override
  void initState() {
    super.initState();
    _image.open(_room);
  }

  @override
  void dispose() {
    _image.onClose();
    super.dispose();
  }

  Future<void> _add(({double yaw, double pitch}) direction) async {
    if (widget.controller.busy.value) return;
    final room = _room;
    final l10n = AppLocalizations.of(context);
    final target = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(title: Text(l10n.linkTarget)),
          for (final other in widget.controller.current)
            if (other.id != room.id)
              ListTile(
                title: Text(other.name),
                onTap: () => Navigator.pop(context, other.id),
              ),
        ],
      ),
    );
    if (target == null) return;
    // Un seul passage par pièce : le replacer remplace l'ancien.
    await widget.controller.setLinks(room, [
      for (final link in room.links)
        if (link.roomId != target) link,
      TourLink(target, direction),
    ]);
  }

  Future<void> _remove(TourRoom room, TourLink link, String name) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteLinkTitle(name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await widget.controller.setLinks(room, [
      for (final other in room.links)
        if (other.roomId != link.roomId) other,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_room.name)),
      body: SafeArea(
        child: Obx(() {
          final rooms = widget.controller.current;
          final room = rooms.firstWhere((room) => room.id == widget.roomId);
          final image = _image.image.value;
          final failure = _image.failure.value;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(Space.md),
                child: Column(
                  children: [
                    Text(l10n.placeLinkHelp),
                    FormFailure(widget.controller),
                  ],
                ),
              ),
              Expanded(
                child: image != null
                    ? ClipRect(
                        child: PanoramaView(
                          image: image,
                          onPick: _add,
                          unavailable: Center(
                            child: Text(l10n.tourUnavailable),
                          ),
                          markers: [
                            for (final link in room.links)
                              for (final target in rooms)
                                if (target.id == link.roomId)
                                  PanoramaMarker(
                                    link.direction,
                                    target.name,
                                    () => _remove(room, link, target.name),
                                  ),
                          ],
                        ),
                      )
                    : failure != null
                    ? LoadFailedMessage(failure, onRetry: _image.retry)
                    : const Center(child: CircularProgressIndicator()),
              ),
            ],
          );
        }),
      ),
    );
  }
}

/// Choisissez une pièce, puis touchez sa place sur le plan.
class PlanEditorPage extends StatefulWidget {
  const PlanEditorPage(this.controller, {super.key});
  final HostTourController controller;

  @override
  State<PlanEditorPage> createState() => _PlanEditorPageState();
}

class _PlanEditorPageState extends State<PlanEditorPage> {
  late String _selected = widget.controller.current.first.id;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.arrangePlan)),
      body: SafeArea(
        child: Obx(() {
          final rooms = widget.controller.current;
          return ListView(
            padding: const EdgeInsets.all(Space.lg),
            children: [
              Text(l10n.arrangePlanHelp),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.sm,
                children: [
                  for (final room in rooms)
                    ChoiceChip(
                      label: Text(room.name),
                      selected: room.id == _selected,
                      onSelected: (_) => setState(() => _selected = room.id),
                    ),
                ],
              ),
              const SizedBox(height: Space.md),
              AspectRatio(
                aspectRatio: 4 / 3,
                child: LayoutBuilder(
                  builder: (context, constraints) => GestureDetector(
                    key: const Key('planEditor'),
                    onTapUp: widget.controller.busy.value
                        ? null
                        : (details) => widget.controller.move(
                            rooms.firstWhere((room) => room.id == _selected),
                            (details.localPosition.dx / constraints.maxWidth)
                                .clamp(0.05, 0.95),
                            (details.localPosition.dy / constraints.maxHeight)
                                .clamp(0.05, 0.95),
                          ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surfaceContainer,
                        border: Border.all(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: RoomPlan(
                        rooms,
                        currentId: _selected,
                        dotRadius: 10,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: Space.md),
              FormFailure(widget.controller),
            ],
          );
        }),
      ),
    );
  }
}
