// A photo kept for a chat: a file in the app's folder (phones) or the picker's blob/data address (web). Read
// through XFile so no dart:io reaches the web build.
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:image_picker/image_picker.dart' show XFile;

import '../../../styles/tokens.dart';

class LocalImage extends StatefulWidget {
  const LocalImage({
    super.key,
    required this.uri,
    required this.width,
    required this.height,
    this.semanticLabel,
  });
  final String uri;
  final double width;
  final double height;
  final String? semanticLabel;

  @override
  State<LocalImage> createState() => _LocalImageState();
}

class _LocalImageState extends State<LocalImage> {
  Future<Uint8List>? _bytes;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(LocalImage old) {
    super.didUpdateWidget(old);
    if (old.uri != widget.uri) _load();
  }

  void _load() =>
      _bytes = widget.uri.isEmpty ? null : XFile(widget.uri).readAsBytes();

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final placeholder = SizedBox(
      width: widget.width,
      height: widget.height,
      child: const ColoredBox(color: ZColors.sunken),
    );
    return FutureBuilder<Uint8List>(
      future: _bytes,
      builder: (context, snap) {
        final data = snap.data;
        if (data == null) {
          return Semantics(
            label: widget.semanticLabel,
            image: true,
            child: placeholder,
          );
        }
        return Image.memory(
          data,
          width: widget.width,
          height: widget.height,
          fit: BoxFit.cover,
          cacheWidth: (widget.width * dpr).round(),
          semanticLabel: widget.semanticLabel,
          excludeFromSemantics: widget.semanticLabel == null,
          gaplessPlayback: true,
          errorBuilder: (_, _, _) => placeholder,
        );
      },
    );
  }
}
