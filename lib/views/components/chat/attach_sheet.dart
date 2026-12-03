// The chat's "+": attach a photo or file (kept on this phone, never uploaded), or jump to a log. Port of
// rn_legacy/components/zeeba/chat/AttachSheet.tsx (expo-image-picker / expo-document-picker → image_picker /
// file_picker). Picked files are copied into the app's folder by ChatBloc.keepAttachment.
import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart';

import '../../../blocs/chat_bloc.dart';
import '../../../styles/tokens.dart';
import '../kit/kit.dart';

// iOS can't present the picker while our sheet is still animating closed.
const _afterClose = kIsWeb ? Duration.zero : Duration(milliseconds: 450);

typedef PickedAttachment = ({
  ChatAttachmentKind kind,
  String uri,
  String name,
  String? mimeType,
});

/// The pickers, swappable in tests.
abstract class AttachPickers {
  Future<List<PickedAttachment>> library(int room);
  Future<List<PickedAttachment>> camera();
  Future<List<PickedAttachment>> files(int room);
}

class CameraDenied implements Exception {}

class DeviceAttachPickers implements AttachPickers {
  const DeviceAttachPickers();

  static List<PickedAttachment> _images(List<XFile> files) => [
    for (final f in files)
      (
        kind: ChatAttachmentKind.image,
        uri: f.path,
        name: f.name.isEmpty ? 'chat.photo_name'.tr() : f.name,
        mimeType: f.mimeType ?? 'image/jpeg',
      ),
  ];

  @override
  Future<List<PickedAttachment>> library(int room) async {
    final picker = ImagePicker();
    if (room > 1) {
      return _images(
        await picker.pickMultiImage(imageQuality: 70, limit: room),
      );
    }
    final one = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
    );
    return one == null ? const [] : _images([one]);
  }

  @override
  Future<List<PickedAttachment>> camera() async {
    try {
      final one = await ImagePicker().pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
      );
      return one == null ? const [] : _images([one]);
    } on PlatformException catch (e) {
      if (e.code.contains('access_denied') || e.code.contains('permission')) {
        throw CameraDenied();
      }
      rethrow;
    }
  }

  @override
  Future<List<PickedAttachment>> files(int room) async {
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const [
        'pdf',
        'txt',
        'jpg',
        'jpeg',
        'png',
        'heic',
        'heif',
        'gif',
        'webp',
      ],
    );
    return [
      for (final f in res.take(room))
        (
          kind: _isImage(f)
              ? ChatAttachmentKind.image
              : ChatAttachmentKind.file,
          uri: f.path ?? f.uri.toString(),
          name: f.name,
          mimeType: f.xFile.mimeType ?? _mimeOf(f.name),
        ),
    ];
  }

  static bool _isImage(PlatformFile f) =>
      (f.xFile.mimeType ?? _mimeOf(f.name) ?? '').startsWith('image/');

  static String? _mimeOf(String name) {
    final ext = name.split('.').last.toLowerCase();
    return switch (ext) {
      'pdf' => 'application/pdf',
      'txt' => 'text/plain',
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'heic' => 'image/heic',
      'heif' => 'image/heif',
      'gif' => 'image/gif',
      'webp' => 'image/webp',
      _ => null,
    };
  }
}

class AttachSheet extends StatelessWidget {
  const AttachSheet({
    super.key,
    required this.visible,
    required this.onClose,
    required this.room,
    required this.onPicked,
    required this.onError,
    required this.onLogBleeding,
    required this.onFullNote,
    this.pickers = const DeviceAttachPickers(),
  });

  final bool visible;
  final VoidCallback onClose;

  /// How many more attachments fit in this message.
  final int room;
  final ValueChanged<List<ChatAttachment>> onPicked;

  /// Shown on the chat screen (the sheet has already closed by then); '' clears it.
  final ValueChanged<String> onError;
  final VoidCallback onLogBleeding;
  final VoidCallback onFullNote;
  final AttachPickers pickers;

  void _after(FutureOr<void> Function() fn) {
    onError('');
    onClose();
    // On web the browser only opens a file chooser straight from the tap.
    if (_afterClose == Duration.zero) {
      unawaited(Future<void>.sync(fn));
      return;
    }
    Timer(_afterClose, () => unawaited(Future<void>.sync(fn)));
  }

  Future<void> _keepAll(List<PickedAttachment> items) async {
    if (items.isEmpty) return;
    onPicked(
      await Future.wait([
        for (final i in items.take(room))
          ChatBloc.keepAttachment(
            kind: i.kind,
            uri: i.uri,
            name: i.name,
            mimeType: i.mimeType,
          ),
      ]),
    );
  }

  void _run(Future<List<PickedAttachment>> Function() pick) => _after(() async {
    try {
      await _keepAll(await pick());
    } on CameraDenied {
      onError('chat.camera_off'.tr());
    } catch (_) {
      onError('chat.attach_failed'.tr());
    }
  });

  @override
  Widget build(BuildContext context) {
    final full = room <= 0;
    return ZSheet(
      visible: visible,
      onClose: onClose,
      title: 'chat.attach_title'.tr(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (full) ...[
            Txt('chat.attach_full'.tr(), variant: TxtVariant.secondary),
            const SizedBox(height: ZSpace.xxs),
          ],
          _Row(
            icon: 'image',
            label: 'chat.attach_photo'.tr(),
            hint: 'chat.attach_photo_hint'.tr(),
            disabled: full,
            onPressed: () => _run(() => pickers.library(room)),
          ),
          if (!kIsWeb)
            _Row(
              icon: 'camera',
              label: 'chat.attach_camera'.tr(),
              disabled: full,
              onPressed: () => _run(pickers.camera),
            ),
          _Row(
            icon: 'paperclip',
            label: 'chat.attach_file'.tr(),
            hint: 'chat.attach_file_hint'.tr(),
            disabled: full,
            onPressed: () => _run(() => pickers.files(room)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              ZSpace.xs,
              ZSpace.xxs,
              ZSpace.xs,
              ZSpace.xs + ZSpace.xxs,
            ),
            child: Txt('chat.attach_stay'.tr(), variant: TxtVariant.caption),
          ),
          _Row(
            icon: 'droplet',
            iconColor: ZColors.clay,
            label: 'chat.attach_bleeding'.tr(),
            onPressed: () => _after(onLogBleeding),
          ),
          _Row(
            icon: 'pen-line',
            label: 'chat.attach_full_note'.tr(),
            onPressed: () => _after(onFullNote),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.iconColor,
    this.hint,
    this.disabled = false,
  });
  final IconName icon;
  final Color? iconColor;
  final String label;
  final String? hint;
  final VoidCallback onPressed;
  final bool disabled;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ZSpace.xxs),
    child: Opacity(
      opacity: disabled ? 0.5 : 1,
      child: PressSpring(
        onPressed: onPressed,
        disabled: disabled,
        scale: false,
        semanticsLabel: hint != null
            ? 'chat.attach_row_a11y'.tr(
                namedArgs: {'label': label, 'hint': hint!},
              )
            : label,
        excludeChildSemantics: true,
        builder: (context, pressed, child) => Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.all(ZSpace.xs),
          decoration: BoxDecoration(
            color: pressed ? ZColors.canvas : null,
            borderRadius: BorderRadius.circular(ZRadii.input),
          ),
          child: child,
        ),
        child: Row(
          children: [
            ZIcon(icon, color: iconColor ?? ZColors.accent),
            const SizedBox(width: ZSpace.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Txt(label, variant: TxtVariant.headline),
                  if (hint != null) Txt(hint!, variant: TxtVariant.secondary),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
