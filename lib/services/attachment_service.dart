import 'dart:io';

import 'package:encrypt/encrypt.dart' as enc;
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';

import '../modelos/attachment.dart';
import 'encryption_service.dart';

class AttachmentTooLargeException implements Exception {
  final int maxMb;
  AttachmentTooLargeException(this.maxMb);

  @override
  String toString() => 'O ficheiro é demasiado grande (máximo $maxMb MB).';
}

// Funções de topo para correrem num isolate (a cifra de ficheiros grandes
// em Dart puro bloquearia a interface).
Uint8List _encryptBytesIsolate(Map<String, Uint8List> args) {
  final key = enc.Key(args['key']!);
  final iv = enc.IV.fromSecureRandom(16);
  final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
  final encrypted = encrypter.encryptBytes(args['data']!, iv: iv);
  final out = Uint8List(16 + encrypted.bytes.length);
  out.setRange(0, 16, iv.bytes);
  out.setRange(16, out.length, encrypted.bytes);
  return out;
}

Uint8List _decryptBytesIsolate(Map<String, Uint8List> args) {
  final key = enc.Key(args['key']!);
  final data = args['data']!;
  final iv = enc.IV(Uint8List.sublistView(data, 0, 16));
  final encrypter = enc.Encrypter(enc.AES(key, mode: enc.AESMode.cbc));
  final decrypted = encrypter.decryptBytes(enc.Encrypted(Uint8List.sublistView(data, 16)), iv: iv);
  return Uint8List.fromList(decrypted);
}

/// Guarda anexos (fotos, vídeos, áudios) cifrados na pasta privada da app.
/// Nada é enviado para a nuvem e nada fica na galeria do telemóvel.
class AttachmentService {
  static const int maxMb = 50;
  static const int _maxBytes = maxMb * 1024 * 1024;

  static Future<Directory> _storeDir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}attachments');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<Directory> _tempDir() async {
    final base = await getTemporaryDirectory();
    final dir = Directory('${base.path}${Platform.pathSeparator}cubik_view');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static String _extOf(String path) {
    final dot = path.lastIndexOf('.');
    if (dot < 0 || dot == path.length - 1) return 'bin';
    return path.substring(dot + 1).toLowerCase();
  }

  static Future<void> _safeDelete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Sem permissões ou já apagado: não é crítico.
    }
  }

  /// Limpa todos os ficheiros temporários decifrados para visualização.
  static Future<void> clearTemp() async {
    try {
      final dir = await _tempDir();
      if (await dir.exists()) {
        await dir.delete(recursive: true);
      }
    } catch (_) {}
  }

  /// Lê o ficheiro original, (nas fotos) remove os metadados EXIF, cifra com AES-256,
  /// guarda como .enc e apaga o original.
  static Future<Attachment> addFile(String sourcePath, AttachmentType type) async {
    final source = File(sourcePath);
    final length = await source.length();
    if (length > _maxBytes) {
      await _safeDelete(source);
      throw AttachmentTooLargeException(maxMb);
    }

    Uint8List bytes;
    String ext;
    if (type == AttachmentType.image) {
      // Reescreve a imagem em JPEG sem EXIF (o GPS e a hora ficam de fora).
      final compressed = await FlutterImageCompress.compressWithFile(
        sourcePath,
        quality: 85,
        format: CompressFormat.jpeg,
        keepExif: false,
      );
      if (compressed == null) {
        await _safeDelete(source);
        throw Exception('Não foi possível processar a imagem.');
      }
      bytes = compressed;
      ext = 'jpg';
    } else {
      bytes = await source.readAsBytes();
      ext = _extOf(sourcePath);
    }

    // Apaga imediatamente o ficheiro original da galeria/câmara
    await _safeDelete(source);

    // Cifra em background isolate
    final key = await EncryptionService.getOrCreateKey();
    final encryptedBytes = await compute(_encryptBytesIsolate, {
      'key': key.bytes,
      'data': bytes,
    });

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final fileName = '$id.enc';
    final dir = await _storeDir();
    final dest = File('${dir.path}${Platform.pathSeparator}$fileName');
    await dest.writeAsBytes(encryptedBytes, flush: true);

    return Attachment(
      id: id,
      type: type,
      fileName: fileName,
      extension: ext,
      sizeBytes: bytes.length,
      createdAt: DateTime.now(),
    );
  }

  /// Decifra o ficheiro cifrado e devolve os bytes decifrados em memória.
  static Future<Uint8List> readBytes(Attachment a) async {
    final dir = await _storeDir();
    final file = File('${dir.path}${Platform.pathSeparator}${a.fileName}');
    if (!await file.exists()) {
      throw Exception('Ficheiro de anexo não encontrado.');
    }

    final encryptedBytes = await file.readAsBytes();
    final key = await EncryptionService.getOrCreateKey();

    return await compute(_decryptBytesIsolate, {
      'key': key.bytes,
      'data': encryptedBytes,
    });
  }

  /// Decifra o anexo para um ficheiro temporário na pasta privada da app (para vídeo/áudio).
  static Future<File> decryptToTempFile(Attachment a) async {
    final bytes = await readBytes(a);
    final dir = await _tempDir();
    final tempFile = File('${dir.path}${Platform.pathSeparator}${a.id}.${a.extension}');
    await tempFile.writeAsBytes(bytes, flush: true);
    return tempFile;
  }

  /// Apaga com segurança uma cópia temporária decifrada.
  static Future<void> deleteTemp(File file) async {
    await _safeDelete(file);
  }

  /// Apaga permanentemente o ficheiro cifrado do anexo.
  static Future<void> deleteFile(Attachment a) async {
    try {
      final dir = await _storeDir();
      final file = File('${dir.path}${Platform.pathSeparator}${a.fileName}');
      await _safeDelete(file);
    } catch (_) {}
  }

  /// Apaga todos os anexos de uma lista.
  static Future<void> deleteAll(List<Attachment> list) async {
    for (final a in list) {
      await deleteFile(a);
    }
  }
}
