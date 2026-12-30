import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vintage_journal/core/media/media_gate.dart';
import 'package:vintage_journal/core/theme/vintage_colors.dart';
import 'package:vintage_journal/features/editor/presentation/widgets/picker_layout.dart';

/// Voice / audio sheet: record button with elapsed time, then a playback
/// row. Returns the recorded file path when the user taps "Add".
Future<String?> showAudioSheet(BuildContext context, {required String outputPath}) {
  return showCompactPicker<String>(
    context,
    builder: (context) => _AudioSheet(outputPath: outputPath),
  );
}

class _AudioSheet extends ConsumerStatefulWidget {
  const _AudioSheet({required this.outputPath});

  /// File the recording is written to (`MediaStorage`, audio folder).
  final String outputPath;

  @override
  ConsumerState<_AudioSheet> createState() => _AudioSheetState();
}

class _AudioSheetState extends ConsumerState<_AudioSheet> {
  VoiceRecorder? _recorder;
  AudioPlayback? _player;
  Timer? _ticker;
  DateTime? _startedAt;
  bool _recording = false;
  bool _playing = false;
  String? _path;
  String? _error;

  @override
  void dispose() {
    _ticker?.cancel();
    _recorder?.dispose();
    _player?.dispose();
    super.dispose();
  }

  Future<void> _toggleRecord() async {
    if (_recording) {
      final path = await _recorder?.stop();
      _ticker?.cancel();
      setState(() {
        _recording = false;
        _path = path ?? _path;
      });
      return;
    }
    try {
      _recorder ??= ref.read(voiceRecorderProvider);
      _startedAt = DateTime.now();
      await _recorder!.start(widget.outputPath);
      setState(() {
        _recording = true;
        _error = null;
      });
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } catch (e) {
      setState(() => _error = 'Microphone unavailable');
    }
  }

  Future<void> _togglePlay() async {
    final path = _path;
    if (path == null) return;
    try {
      _player ??= ref.read(audioPlaybackProvider);
      if (_playing) {
        await _player!.stop();
        setState(() => _playing = false);
      } else {
        await _player!.play(path);
        setState(() => _playing = true);
      }
    } catch (e) {
      setState(() => _error = 'Playback unavailable');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = VintageColors.of(context);
    final elapsed = _startedAt == null
        ? Duration.zero
        : DateTime.now().difference(_startedAt!);
    String two(int n) => n.toString().padLeft(2, '0');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Voice note', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(
              '${two(elapsed.inMinutes)}:${two(elapsed.inSeconds % 60)}',
              key: const ValueKey('audio-elapsed'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (_error != null)
              Text(_error!, style: TextStyle(color: colors.inkSecondary)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filled(
                  key: const ValueKey('audio-record'),
                  tooltip: _recording ? 'Stop recording' : 'Record',
                  style: IconButton.styleFrom(
                    backgroundColor: _recording ? colors.inkPrimary : colors.accentPrimary,
                  ),
                  icon: Icon(_recording ? Icons.stop : Icons.mic),
                  onPressed: _toggleRecord,
                ),
                const SizedBox(width: 16),
                IconButton(
                  key: const ValueKey('audio-play'),
                  tooltip: 'Play',
                  icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
                  onPressed: _path == null ? null : _togglePlay,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  key: const ValueKey('audio-add'),
                  onPressed: _path == null ? null : () => Navigator.pop(context, _path),
                  child: const Text('Add'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
