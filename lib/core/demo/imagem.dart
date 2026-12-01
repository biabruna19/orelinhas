import 'dart:convert';

import 'package:flutter/widgets.dart';

/// Imagens da demonstração podem ser:
/// - 'asset:assets/pets/mel.webp' (fotos de exemplo, dentro do app)
/// - 'data:image/...;base64,...' (fotos enviadas pela pessoa, salvas no navegador)
/// - uma URL comum.
ImageProvider imagemDe(String url) {
  if (url.startsWith('asset:')) return AssetImage(url.substring(6));
  if (url.startsWith('data:')) return MemoryImage(base64Decode(url.substring(url.indexOf(',') + 1)));
  return NetworkImage(url);
}
