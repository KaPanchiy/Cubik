import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../modelos/attachment.dart';
import '../modelos/incident_model.dart';
import '../screens/entry_detail_screen.dart';
import 'attachment_service.dart';
import 'diary_repository.dart';

class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key});

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  List<IncidentEntry> _entries = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    AttachmentService.clearTemp();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    final entries = await DiaryRepository.getEntries();
    if (mounted) {
      setState(() {
        _entries = entries;
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteEntry(IncidentEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF18243A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Eliminar Ocorrência', style: TextStyle(color: Color(0xFFF1DAC4))),
        content: const Text(
          'Tem a certeza de que deseja eliminar este registo? Esta ação apagará o registo local e da nuvem.',
          style: TextStyle(color: Color(0xFFF1DAC4)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF48A9A6))),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFC86B68)),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await DiaryRepository.deleteEntry(entry.id);
      _loadEntries();
    }
  }

  void _openNewEntryModal() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    String selectedCategory = 'Outro';
    String selectedSeverity = 'Baixa';
    DateTime selectedDate = DateTime.now();
    final pending = <Attachment>[]; // anexos já cifrados, ainda não ligados a uma entrada
    bool saved = false;
    bool busy = false;
    String? attachError;

    final categories = [
      'Agressão Verbal',
      'Agressão Física',
      'Ameaça',
      'Controlo Financeiro',
      'Isolamento Social',
      'Perseguição',
      'Outro',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF18243A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Novo Registo',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFF1DAC4),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFFF1DAC4)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Data
                    InkWell(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                          builder: (context, child) => Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: const ColorScheme.dark(primary: Color(0xFF48A9A6)),
                            ),
                            child: child!,
                          ),
                        );
                        if (picked != null) setModalState(() => selectedDate = picked);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: const Color(0xFF23324D),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today, color: Color(0xFF48A9A6), size: 20),
                            const SizedBox(width: 12),
                            Text(
                              '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}',
                              style: const TextStyle(color: Color(0xFFF1DAC4), fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Título
                    TextField(
                      controller: titleController,
                      style: const TextStyle(color: Color(0xFFF1DAC4)),
                      decoration: InputDecoration(
                        labelText: 'Título da Ocorrência',
                        labelStyle: const TextStyle(color: Color(0xFF48A9A6)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF48A9A6)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF48A9A6), width: 2),
                        ),
                        prefixIcon: const Icon(Icons.title, color: Color(0xFF48A9A6)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Categoria
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      dropdownColor: const Color(0xFF23324D),
                      style: const TextStyle(color: Color(0xFFF1DAC4)),
                      decoration: InputDecoration(
                        labelText: 'Categoria',
                        labelStyle: const TextStyle(color: Color(0xFF48A9A6)),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF48A9A6)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF48A9A6), width: 2),
                        ),
                        prefixIcon: const Icon(Icons.category, color: Color(0xFF48A9A6)),
                      ),
                      items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                      onChanged: (val) => setModalState(() => selectedCategory = val ?? 'Outro'),
                    ),
                    const SizedBox(height: 16),

                    // Gravidade
                    const Text('Gravidade', style: TextStyle(color: Color(0xFF48A9A6), fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _severityChip(setModalState, 'Baixa', const Color(0xFF48A9A6), selectedSeverity, (v) => selectedSeverity = v),
                        const SizedBox(width: 8),
                        _severityChip(setModalState, 'Média', Colors.orange, selectedSeverity, (v) => selectedSeverity = v),
                        const SizedBox(width: 8),
                        _severityChip(setModalState, 'Alta', const Color(0xFFC86B68), selectedSeverity, (v) => selectedSeverity = v),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Descrição
                    TextField(
                      controller: descController,
                      maxLines: 4,
                      style: const TextStyle(color: Color(0xFFF1DAC4)),
                      decoration: InputDecoration(
                        labelText: 'Descrição do incidente (cifrada no envio)',
                        labelStyle: const TextStyle(color: Color(0xFF48A9A6)),
                        alignLabelWithHint: true,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF48A9A6)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: Color(0xFF48A9A6), width: 2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Anexos
                    if (pending.isNotEmpty)
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (final a in pending)
                            Chip(
                              backgroundColor: const Color(0xFF23324D),
                              avatar: Icon(attachmentIcon(a.type), size: 16, color: const Color(0xFF48A9A6)),
                              label: Text(
                                '${attachmentLabel(a.type)} · ${formatBytes(a.sizeBytes)}',
                                style: const TextStyle(color: Color(0xFFF1DAC4), fontSize: 12),
                              ),
                              deleteIconColor: const Color(0xFFC86B68),
                              onDeleted: () async {
                                setModalState(() => pending.remove(a));
                                await AttachmentService.deleteAll([a]);
                              },
                            ),
                        ],
                      ),
                    if (attachError != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(attachError!, style: const TextStyle(color: Color(0xFFC86B68), fontSize: 12)),
                      ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF48A9A6),
                        side: const BorderSide(color: Color(0xFF48A9A6)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: busy
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.attach_file),
                      label: Text(busy ? 'A cifrar o anexo...' : 'Anexar foto, vídeo ou áudio'),
                      onPressed: busy
                          ? null
                          : () async {
                              setModalState(() => attachError = null);
                              try {
                                final att = await _pickAttachment(
                                  context,
                                  () => setModalState(() => busy = true),
                                );
                                if (att != null && context.mounted) {
                                  setModalState(() => pending.add(att));
                                }
                              } on AttachmentTooLargeException catch (e) {
                                if (context.mounted) setModalState(() => attachError = e.toString());
                              } catch (_) {
                                if (context.mounted) {
                                  setModalState(() => attachError = 'Não foi possível adicionar o anexo.');
                                }
                              } finally {
                                if (context.mounted) setModalState(() => busy = false);
                              }
                            },
                    ),
                    const SizedBox(height: 24),

                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF48A9A6),
                        foregroundColor: const Color(0xFF18243A),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      icon: const Icon(Icons.save),
                      label: const Text('Guardar Registo Cifrado', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      onPressed: () async {
                        if (titleController.text.trim().isEmpty || busy) return;
                        final entry = IncidentEntry(
                          id: DateTime.now().millisecondsSinceEpoch.toString(),
                          title: titleController.text.trim(),
                          date: selectedDate,
                          description: descController.text.trim(),
                          category: selectedCategory,
                          severity: selectedSeverity,
                          attachments: List.of(pending),
                        );

                        saved = true;
                        Navigator.pop(context);
                        await DiaryRepository.saveEntry(entry);
                        _loadEntries();
                      },
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      // Se o painel fechou sem guardar, apaga os anexos que ficaram a meio
      if (!saved) AttachmentService.deleteAll(pending);
    });
  }

  Future<Attachment?> _pickAttachment(BuildContext sheetContext, VoidCallback onProcessing) async {
    Widget option(BuildContext ctx, IconData icon, String label, String value) {
      return ListTile(
        leading: Icon(icon, color: const Color(0xFF48A9A6)),
        title: Text(label, style: const TextStyle(color: Color(0xFFF1DAC4))),
        onTap: () => Navigator.pop(ctx, value),
      );
    }

    final choice = await showModalBottomSheet<String>(
      context: sheetContext,
      backgroundColor: const Color(0xFF23324D),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            option(ctx, Icons.photo_camera_outlined, 'Tirar foto', 'photo_camera'),
            option(ctx, Icons.photo_library_outlined, 'Foto da galeria', 'photo_gallery'),
            option(ctx, Icons.videocam_outlined, 'Gravar vídeo', 'video_camera'),
            option(ctx, Icons.video_library_outlined, 'Vídeo da galeria', 'video_gallery'),
            option(ctx, Icons.mic_none, 'Gravar áudio', 'audio'),
          ],
        ),
      ),
    );
    if (choice == null || !sheetContext.mounted) return null;

    final picker = ImagePicker();
    String? path;
    AttachmentType type = AttachmentType.image;

    if (choice == 'photo_camera') {
      path = (await picker.pickImage(source: ImageSource.camera))?.path;
    } else if (choice == 'photo_gallery') {
      path = (await picker.pickImage(source: ImageSource.gallery))?.path;
    } else if (choice == 'video_camera') {
      type = AttachmentType.video;
      path = (await picker.pickVideo(source: ImageSource.camera, maxDuration: const Duration(minutes: 2)))?.path;
    } else if (choice == 'video_gallery') {
      type = AttachmentType.video;
      path = (await picker.pickVideo(source: ImageSource.gallery))?.path;
    } else if (choice == 'audio') {
      type = AttachmentType.audio;
      path = await showDialog<String>(
        context: sheetContext,
        barrierDismissible: false,
        builder: (_) => const _AudioRecorderDialog(),
      );
    }

    if (path == null) return null;
    onProcessing();
    return AttachmentService.addFile(path, type);
  }

  Widget _severityChip(
    StateSetter setModalState,
    String value,
    Color color,
    String selected,
    Function(String) onSelected,
  ) {
    final isSelected = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setModalState(() => onSelected(value)),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? color.withValues(alpha: 0.25) : const Color(0xFF23324D),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: isSelected ? color : color.withValues(alpha: 0.3), width: isSelected ? 2 : 1),
          ),
          child: Center(
            child: Text(
              value,
              style: TextStyle(
                color: isSelected ? color : const Color(0xFFF1DAC4),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _severityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'alta':
      case 'elevado':
        return const Color(0xFFC86B68);
      case 'média':
      case 'medio':
        return Colors.orange;
      default:
        return const Color(0xFF48A9A6);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF48A9A6)))
          : _entries.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.book_outlined, size: 72, color: const Color(0xFF48A9A6).withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      const Text(
                        'Nenhum registo ainda',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFFF1DAC4)),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Toque no botão + para registar uma ocorrência segura',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14, color: Color(0xFFF1DAC4)),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _entries.length,
                  itemBuilder: (context, index) {
                    final entry = _entries[index];
                    final color = _severityColor(entry.severity);
                    return Card(
                      clipBehavior: Clip.antiAlias,
                      color: const Color(0xFF23324D),
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: BorderSide(color: color.withValues(alpha: 0.5)),
                      ),
                      child: InkWell(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EntryDetailScreen(entry: entry)),
                        ),
                        child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    entry.title,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFFF1DAC4)),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: color.withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    entry.severity,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, size: 20, color: Color(0xFFC86B68)),
                                  tooltip: 'Eliminar registo',
                                  onPressed: () => _deleteEntry(entry),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(Icons.calendar_today, size: 13, color: const Color(0xFF48A9A6).withValues(alpha: 0.7)),
                                const SizedBox(width: 4),
                                Text(
                                  '${entry.date.day.toString().padLeft(2, '0')}/${entry.date.month.toString().padLeft(2, '0')}/${entry.date.year}',
                                  style: TextStyle(fontSize: 12, color: const Color(0xFFF1DAC4).withValues(alpha: 0.7)),
                                ),
                                const SizedBox(width: 12),
                                Icon(Icons.label_outline, size: 13, color: const Color(0xFF48A9A6).withValues(alpha: 0.7)),
                                const SizedBox(width: 4),
                                Text(
                                  entry.category,
                                  style: TextStyle(fontSize: 12, color: const Color(0xFFF1DAC4).withValues(alpha: 0.7)),
                                ),
                              ],
                            ),
                            if (entry.description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                entry.description,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, height: 1.4, color: const Color(0xFFF1DAC4).withValues(alpha: 0.85)),
                              ),
                            ],
                            if (entry.attachments.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  const Icon(Icons.attach_file, size: 14, color: Color(0xFF48A9A6)),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${entry.attachments.length} anexo(s)',
                                    style: TextStyle(fontSize: 12, color: const Color(0xFFF1DAC4).withValues(alpha: 0.7)),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF48A9A6),
        foregroundColor: const Color(0xFF18243A),
        icon: const Icon(Icons.add),
        label: const Text('Registar Ocorrência', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: _openNewEntryModal,
      ),
    );
  }
}

/// Diálogo simples para gravar áudio (devolve o caminho do ficheiro ou null).
class _AudioRecorderDialog extends StatefulWidget {
  const _AudioRecorderDialog();

  @override
  State<_AudioRecorderDialog> createState() => _AudioRecorderDialogState();
}

class _AudioRecorderDialogState extends State<_AudioRecorderDialog> {
  final AudioRecorder _recorder = AudioRecorder();
  bool _recording = false;
  int _seconds = 0;
  Timer? _timer;
  String? _error;

  Future<void> _start() async {
    try {
      if (!await _recorder.hasPermission()) {
        setState(() => _error = 'Sem permissão para usar o microfone.');
        return;
      }
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/rec_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc), path: path);
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() => _seconds++);
        if (_seconds >= 600) _stop(); // máximo de 10 minutos
      });
      setState(() {
        _recording = true;
        _error = null;
      });
    } catch (_) {
      setState(() => _error = 'Não foi possível iniciar a gravação.');
    }
  }

  Future<void> _stop() async {
    _timer?.cancel();
    final path = await _recorder.stop();
    if (mounted) Navigator.pop(context, path);
  }

  Future<void> _cancel() async {
    _timer?.cancel();
    if (_recording) await _recorder.cancel();
    if (mounted) Navigator.pop(context, null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  String get _time {
    final m = (_seconds ~/ 60).toString().padLeft(2, '0');
    final s = (_seconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF18243A),
      title: const Text('Gravar áudio', style: TextStyle(color: Color(0xFFF1DAC4))),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_recording ? Icons.mic : Icons.mic_none, size: 48, color: _recording ? const Color(0xFFC86B68) : const Color(0xFF48A9A6)),
          const SizedBox(height: 8),
          Text(_time, style: const TextStyle(fontSize: 22, color: Color(0xFFF1DAC4))),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Color(0xFFC86B68), fontSize: 12)),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: _cancel,
          child: const Text('Cancelar', style: TextStyle(color: Color(0xFF48A9A6))),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: _recording ? const Color(0xFFC86B68) : const Color(0xFF48A9A6)),
          onPressed: _recording ? _stop : _start,
          child: Text(_recording ? 'Parar e guardar' : 'Gravar', style: const TextStyle(color: Colors.white)),
        ),
      ],
    );
  }
}
