import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:convert';
import 'package:mime/mime.dart';
import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/logger/app_logger.dart';

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  final _logger = AppLogger.category('StorageService');

  StorageService();

  static const _maxFileSize = 5 * 1024 * 1024; // 5 MB
  static const _allowedExtensions = ['jpg', 'jpeg', 'png', 'webp'];

  /// Faz upload de uma imagem a partir de bytes.
  /// [bytes] são os bytes do arquivo de imagem.
  /// [fileName] é o nome do arquivo (usado para determinar extensão).
  /// [bucket] é o nome do bucket no Supabase Storage.
  /// [folder] é o prefixo opcional (ex.: id do usuário) para organizar.
  /// Retorna a URL pública da imagem.
  Future<String> uploadImage({
    required Uint8List bytes,
    required String fileName,
    required String bucket,
    String? folder,
  }) async {
    _logger.i(
      'Iniciando upload de imagem',
      context: {'fileName': fileName, 'bucket': bucket},
    );

    // Verifica tamanho
    if (bytes.length > _maxFileSize) {
      _logger.w(
        'Arquivo excede tamanho máximo',
        context: {'size': bytes.length, 'max': _maxFileSize},
      );
      throw ValidationException('A imagem deve ter no máximo 5 MB.');
    }

    // Verifica extensão
    final extension = fileName.split('.').last.toLowerCase();
    final mimeType = lookupMimeType(fileName, headerBytes: bytes);
    if (!_allowedExtensions.contains(extension) ||
        (mimeType != null && !mimeType.startsWith('image/'))) {
      _logger.w(
        'Formato de arquivo não permitido',
        context: {'extension': extension, 'mime': mimeType},
      );
      throw ValidationException(
        'Formato de imagem inválido. Use JPEG, PNG ou WebP.',
      );
    }

    // Na demonstração a imagem fica salva junto com os dados, em base64
    // (antes ia para o Supabase Storage).
    final tipo = mimeType ?? 'image/$extension';
    final url = 'data:$tipo;base64,${base64Encode(bytes)}';
    _logger.i('Imagem preparada para salvar no navegador', context: {'bytes': bytes.length, 'bucket': bucket, 'folder': folder});
    return url;
  }

  /// Remove uma imagem do bucket, se existir.
  Future<void> deleteImage(String bucket, String path) async {
    // nada a remover: a imagem vive dentro do próprio registro
  }
}
