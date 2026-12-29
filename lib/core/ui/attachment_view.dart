import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';

import '../i18n/strings.dart';
import '../theme/tokens.dart';

/// A picture answered in a report: shown where it belongs, and opened full
/// screen when it is tapped. It never leaves the app for a browser tab - the
/// person is looking at a picture of their own work, not a web page.
class AttachmentImage extends StatelessWidget {
  const AttachmentImage({
    super.key,
    required this.url,
    this.caption,
    this.height = 160,
  });

  final String url;
  final String? caption;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final label = (caption ?? '').trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TypeScale.label.copyWith(color: context.colors.textMuted),
          ),
          const SizedBox(height: Space.xxs),
        ],
        GestureDetector(
          onTap: () => showDialog<void>(
            context: context,
            barrierColor: Colors.black54,
            builder: (_) => _ImageViewer(url: url, caption: label),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Radii.md),
            child: Image.network(
              url,
              height: height,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, _, _) => Text(
                s.fileCouldNotOpen,
                style: TypeScale.bodySmall.copyWith(
                  color: context.colors.rejected,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The picture, as large as the screen allows, with a way out.
class _ImageViewer extends StatelessWidget {
  const _ImageViewer({required this.url, required this.caption});

  final String url;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    return Dialog(
      backgroundColor: context.colors.surface,
      insetPadding: const EdgeInsets.all(Space.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  caption.isEmpty ? s.imageAttached : caption,
                  style: TypeScale.title,
                ),
              ),
              IconButton(
                tooltip: s.close,
                icon: const Icon(Icons.close),
                color: context.colors.textMuted,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          Flexible(
            child: InteractiveViewer(
              maxScale: 4,
              child: Image.network(
                url,
                fit: BoxFit.contain,
                errorBuilder: (context, _, _) => Padding(
                  padding: const EdgeInsets.all(Space.lg),
                  child: Text(
                    s.fileCouldNotOpen,
                    style: TypeScale.body.copyWith(
                      color: context.colors.rejected,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A voice note answered in a report: it plays where it sits, so the person
/// hears it without leaving the task they are reading.
class AttachmentAudio extends StatefulWidget {
  const AttachmentAudio({
    super.key,
    required this.url,
    this.caption,
    this.compact = false,
  });

  final String url;
  final String? caption;

  /// A row that only holds the button: the caption and the details sit beside
  /// it, the way the Voice tab lays a note out.
  final bool compact;

  @override
  State<AttachmentAudio> createState() => _AttachmentAudioState();
}

class _AttachmentAudioState extends State<AttachmentAudio> {
  final _player = AudioPlayer();
  bool _playing = false;
  bool _failed = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    final s = context.strings;
    if (_playing) {
      await _player.stop();
      if (mounted) setState(() => _playing = false);
      return;
    }
    try {
      await _player.setUrl(widget.url);
      setState(() {
        _playing = true;
        _failed = false;
      });
      await _player.play();
      if (mounted) setState(() => _playing = false);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _playing = false;
        _failed = true;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.fileCouldNotOpen)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.strings;
    final label = (widget.caption ?? '').trim();
    if (widget.compact) return _button(context, s);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TypeScale.label.copyWith(color: context.colors.textMuted),
          ),
          const SizedBox(height: Space.xxs),
        ],
        Row(
          children: [
            IconButton(
              tooltip: _playing ? s.stopPlaying : s.playRecording,
              onPressed: _toggle,
              icon: Icon(_playing ? Icons.stop : Icons.play_arrow),
              color: context.colors.accent,
            ),
            Text(
              _playing ? s.playing : s.voiceAttached,
              style: TypeScale.bodySmall.copyWith(
                color: _failed
                    ? context.colors.rejected
                    : context.colors.textMuted,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// The round button the Voice tab uses on its own.
  Widget _button(BuildContext context, AppStrings s) {
    return Tooltip(
      message: _playing ? s.stopPlaying : s.playRecording,
      child: InkWell(
        onTap: _toggle,
        customBorder: const CircleBorder(),
        child: Container(
          width: Sizes.avatar,
          height: Sizes.avatar,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _playing
                ? context.colors.accent
                : context.colors.surfaceRaised,
            border: Border.all(color: context.colors.borderStrong),
          ),
          child: Icon(
            _playing ? Icons.stop : Icons.play_arrow,
            size: Sizes.iconSm,
            color: _playing ? context.colors.onAccent : context.colors.accent,
          ),
        ),
      ),
    );
  }
}
