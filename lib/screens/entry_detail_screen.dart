import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../modelos/attachment.dart';
import '../modelos/incident_model.dart';
import '../services/attachment_service.dart';

const Color _bg = Color(0xFF18243A);
const Color _card = Color(0xFF23324D);
const Color _teal = Color(0xFF48A9A6);
const Color _text = Color(0xFFF1DAC4);
const Color _red = Color(0xFFC86B68);

String _fmtDate(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Detalhe de uma ocorrência: descrição completa e lista de anexos.
class EntryDetailScreen extends StatelessWidget {
  final IncidentEntry entry;
  const EntryDetailScreen({super.key, required this.entry});

  void _open(BuildContext context, Attachment a) {
    final Widget page = switch (a.type) {
      AttachmentType.image => _ImageViewerScreen(attachment: a),
      AttachmentType.video => _VideoViewerScreen(attachment: a),
      AttachmentType.audio => _AudioViewerScreen(attachment: a),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _bg,
        foregroundColor: _text,
        title: Text(entry.title, overflow: TextOverflow.ellipsis),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_fmtDate(entry.date)}  ·  ${entry.category}  ·  ${entry.severity}',
            style: TextStyle(fontSize: 13, color: _text.withValues(alpha: 0.7)),
          ),
          const SizedBox(height: 16),
          if (entry.description.isNotEmpty)
            SelectableText(
              entry.description,
              style: const TextStyle(fontSize: 15, height: 1.5, color: _text),
            )
          else
            Text('Sem descrição.', style: TextStyle(color: _text.withValues(alpha: 0.6))),
          const SizedBox(height: 24),
          const Text('Anexos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: _teal)),
          const SizedBox(height: 8),
          if (entry.attachments.isEmpty)
            Text('Esta ocorrência não tem anexos.', style: TextStyle(color: _text.withValues(alpha: 0.6)))
          else
            for (final a in entry.attachments)
              Card(
                color: _card,
                child: ListTile(
                  leading: Icon(attachmentIcon(a.type), color: _teal),
                  title: Text(attachmentLabel(a.type), style: const TextStyle(color: _text)),
                  subtitle: Text(
                    '${formatBytes(a.sizeBytes)} · ${_fmtDate(a.createdAt)}',
                    style: TextStyle(color: _text.withValues(alpha: 0.6)),
                  ),
                  trailing: const Icon(Icons.chevron_right, color: _teal),
                  onTap: () => _open(context, a),
                ),
              ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- Foto

class _ImageViewerScreen extends StatefulWidget {
  final Attachment attachment;
  const _ImageViewerScreen({required this.attachment});

  @override
  State<_ImageViewerScreen> createState() => _ImageViewerScreenState();
}

class _ImageViewerScreenState extends State<_ImageViewerScreen> {
  late final Future<Uint8List> _future = AttachmentService.readBytes(widget.attachment);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: _bg, foregroundColor: _text, title: const Text('Foto')),
      body: FutureBuilder<Uint8List>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Não foi possível abrir o anexo.', style: TextStyle(color: _red)));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator(color: _teal));
          }
          return InteractiveViewer(child: Center(child: Image.memory(snapshot.data!)));
        },
      ),
    );
  }
}

// --------------------------------------------------------------- Vídeo

class _VideoViewerScreen extends StatefulWidget {
  final Attachment attachment;
  const _VideoViewerScreen({required this.attachment});

  @override
  State<_VideoViewerScreen> createState() => _VideoViewerScreenState();
}

class _VideoViewerScreenState extends State<_VideoViewerScreen> {
  VideoPlayerController? _controller;
  File? _tempFile;
  String? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final file = await AttachmentService.decryptToTempFile(widget.attachment);
      _tempFile = file;
      final c = VideoPlayerController.file(file);
      await c.initialize();
      if (!mounted) {
        await c.dispose();
        return;
      }
      c.addListener(() {
        if (mounted) setState(() {});
      });
      setState(() => _controller = c);
      await c.play();
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível abrir o vídeo.');
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    final f = _tempFile;
    if (f != null) AttachmentService.deleteTemp(f); // apaga a cópia decifrada
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: _bg, foregroundColor: _text, title: const Text('Vídeo')),
      body: _error != null
          ? Center(child: Text(_error!, style: const TextStyle(color: _red)))
          : c == null
              ? const Center(child: CircularProgressIndicator(color: _teal))
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AspectRatio(aspectRatio: c.value.aspectRatio, child: VideoPlayer(c)),
                    const SizedBox(height: 8),
                    VideoProgressIndicator(c, allowScrubbing: true, colors: const VideoProgressColors(playedColor: _teal)),
                    IconButton(
                      iconSize: 44,
                      color: _teal,
                      icon: Icon(c.value.isPlaying ? Icons.pause_circle : Icons.play_circle),
                      onPressed: () => c.value.isPlaying ? c.pause() : c.play(),
                    ),
                  ],
                ),
    );
  }
}

// --------------------------------------------------------------- Áudio

class _AudioViewerScreen extends StatefulWidget {
  final Attachment attachment;
  const _AudioViewerScreen({required this.attachment});

  @override
  State<_AudioViewerScreen> createState() => _AudioViewerScreenState();
}

class _AudioViewerScreenState extends State<_AudioViewerScreen> {
  final AudioPlayer _player = AudioPlayer();
  final List<StreamSubscription<dynamic>> _subs = [];
  File? _tempFile;
  bool _ready = false;
  bool _playing = false;
  bool _completed = false;
  String? _error;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final file = await AttachmentService.decryptToTempFile(widget.attachment);
      _tempFile = file;
      _subs.add(_player.onPlayerStateChanged.listen((s) {
        if (mounted) setState(() => _playing = s == PlayerState.playing);
      }));
      _subs.add(_player.onPositionChanged.listen((p) {
        if (mounted) setState(() => _position = p);
      }));
      _subs.add(_player.onDurationChanged.listen((d) {
        if (mounted) setState(() => _duration = d);
      }));
      _subs.add(_player.onPlayerComplete.listen((_) {
        if (mounted) setState(() => _completed = true);
      }));
      if (!mounted) return;
      setState(() => _ready = true);
      await _player.play(DeviceFileSource(file.path));
    } catch (_) {
      if (mounted) setState(() => _error = 'Não foi possível abrir o áudio.');
    }
  }

  Future<void> _toggle() async {
    final file = _tempFile;
    if (file == null) return;
    if (_playing) {
      await _player.pause();
    } else if (_completed) {
      _completed = false;
      await _player.play(DeviceFileSource(file.path));
    } else {
      await _player.resume();
    }
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    final f = _tempFile;
    if (f != null) AttachmentService.deleteTemp(f); // apaga a cópia decifrada
    super.dispose();
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final maxMs = _duration.inMilliseconds;
    final posMs = _position.inMilliseconds.clamp(0, maxMs > 0 ? maxMs : 0);
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(backgroundColor: _bg, foregroundColor: _text, title: const Text('Áudio')),
      body: Center(
        child: _error != null
            ? Text(_error!, style: const TextStyle(color: _red))
            : !_ready
                ? const CircularProgressIndicator(color: _teal)
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        iconSize: 72,
                        color: _teal,
                        icon: Icon(_playing ? Icons.pause_circle : Icons.play_circle),
                        onPressed: _toggle,
                      ),
                      if (maxMs > 0)
                        Slider(
                          activeColor: _teal,
                          value: posMs.toDouble(),
                          max: maxMs.toDouble(),
                          onChanged: (v) => _player.seek(Duration(milliseconds: v.toInt())),
                        ),
                      Text('${_fmt(_position)} / ${_fmt(_duration)}', style: const TextStyle(color: _text)),
                    ],
                  ),
      ),
    );
  }
}
