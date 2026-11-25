import 'package:flutter/material.dart' show IconData, Icons;

enum AttachmentType { image, video, audio }

/// Metadados de um anexo. O ficheiro em si fica cifrado (.enc) na pasta
/// privada da app; aqui só guardamos como o encontrar e o que é.
class Attachment {
  final String id;
  final AttachmentType type;
  final String fileName; // ex.: 1731900000000000.enc
  final String extension; // extensão original, sem ponto: jpg, mp4, m4a
  final int sizeBytes;
  final DateTime createdAt;

  const Attachment({
    required this.id,
    required this.type,
    required this.fileName,
    required this.extension,
    required this.sizeBytes,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'fileName': fileName,
        'extension': extension,
        'sizeBytes': sizeBytes,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id']?.toString() ?? '',
      type: AttachmentType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => AttachmentType.image,
      ),
      fileName: json['fileName']?.toString() ?? '',
      extension: json['extension']?.toString() ?? '',
      sizeBytes: json['sizeBytes'] is int ? json['sizeBytes'] as int : 0,
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

IconData attachmentIcon(AttachmentType type) {
  switch (type) {
    case AttachmentType.image:
      return Icons.photo_outlined;
    case AttachmentType.video:
      return Icons.videocam_outlined;
    case AttachmentType.audio:
      return Icons.mic_none;
  }
}

String attachmentLabel(AttachmentType type) {
  switch (type) {
    case AttachmentType.image:
      return 'Foto';
    case AttachmentType.video:
      return 'Vídeo';
    case AttachmentType.audio:
      return 'Áudio';
  }
}

String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
}
