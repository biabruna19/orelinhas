import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// IA provisória (modo demonstração).
///
/// 1. Identificação de raça pela foto: lê as cores da imagem (pelagem clara,
///    escura, caramelo, cinza...) e sugere as raças mais prováveis para o tipo
///    de animal. É uma simulação: não usa um modelo de visão de verdade.
/// 2. Correspondência: compara um pet encontrado com os pets perdidos
///    (tipo, raça, distância e data) e calcula a semelhança.

class SugestaoRaca {
  const SugestaoRaca(this.raca, this.confianca);
  final String raca;
  final int confianca; // 0 a 100
}

class AnaliseFoto {
  const AnaliseFoto({required this.pelagem, required this.sugestoes});
  final String pelagem;
  final List<SugestaoRaca> sugestoes;
}

// Fotos de exemplo já "conhecidas" pela IA (resultado igual ao do TCC)
const _conhecidas = <String, List<String>>{
  'mel': ['Golden Retriever', 'Labrador Retriever', 'Vira-lata caramelo'],
  'encontrado-golden': ['Golden Retriever', 'Labrador Retriever', 'Vira-lata caramelo'],
  'pacoca': ['Vira-lata caramelo', 'Pinscher', 'Basenji'],
  'feijao': ['Pug', 'Buldogue Francês', 'Boston Terrier'],
  'bob': ['Beagle', 'Foxhound', 'Vira-lata caramelo'],
  'laranjinha': ['Sem raça definida (laranja)', 'Persa', 'Maine Coon'],
  'tigrinho': ['Sem raça definida (rajado)', 'American Shorthair', 'British Shorthair'],
  'nina': ['Sem raça definida (laranja)', 'Maine Coon', 'Persa'],
  'luna': ['Sem raça definida (branco e cinza)', 'Angorá Turco', 'Ragdoll'],
};

const _racas = <String, Map<String, List<String>>>{
  'dog': {
    'clara': ['Golden Retriever', 'Labrador Retriever', 'Maltês', 'Shih Tzu'],
    'caramelo': ['Vira-lata caramelo', 'Golden Retriever', 'Beagle', 'Pinscher'],
    'escura': ['Labrador Retriever (preto)', 'Rottweiler', 'Pug', 'Vira-lata preto'],
    'cinza': ['Husky Siberiano', 'Schnauzer', 'Poodle', 'Weimaraner'],
    'marrom': ['Dachshund', 'Beagle', 'Boxer', 'Vira-lata'],
  },
  'cat': {
    'clara': ['Angorá Turco', 'Persa', 'Sem raça definida (branco)'],
    'caramelo': ['Sem raça definida (laranja)', 'Maine Coon', 'Persa'],
    'escura': ['Sem raça definida (preto)', 'Bombay', 'Persa'],
    'cinza': ['Sem raça definida (rajado)', 'British Shorthair', 'Azul Russo'],
    'marrom': ['Sem raça definida (rajado)', 'Bengal', 'Maine Coon'],
  },
  'other': {
    'clara': ['Coelho', 'Porquinho-da-índia'],
    'caramelo': ['Hamster', 'Porquinho-da-índia'],
    'escura': ['Coelho', 'Furão'],
    'cinza': ['Calopsita', 'Chinchila'],
    'marrom': ['Porquinho-da-índia', 'Hamster'],
  },
};

const _nomePelagem = {'clara': 'clara', 'caramelo': 'caramelo/dourada', 'escura': 'escura', 'cinza': 'cinza ou rajada', 'marrom': 'marrom'};

/// Identifica a raça a partir dos bytes da foto.
Future<AnaliseFoto> identificarRaca(Uint8List bytes, String tipo, {String? nomeArquivo}) async {
  // tempo de "processamento" para a interface mostrar a análise
  await Future<void>.delayed(const Duration(milliseconds: 1600));
  final chave = nomeArquivo?.split('/').last.split('.').first;
  final grupo = await _pelagem(bytes);
  final semente = bytes.fold<int>(0, (h, b) => (h * 31 + b) & 0x7fffffff);
  final lista = (chave != null && _conhecidas.containsKey(chave))
      ? _conhecidas[chave]!
      : (_racas[tipo] ?? _racas['dog']!)[grupo]!;
  final principal = 74 + semente % 20; // 74 a 93%
  final resto = 100 - principal;
  final segunda = (resto * 0.65).round();
  return AnaliseFoto(
    pelagem: _nomePelagem[grupo]!,
    sugestoes: [
      SugestaoRaca(lista[0], principal),
      if (lista.length > 1) SugestaoRaca(lista[1], segunda),
      if (lista.length > 2) SugestaoRaca(lista[2], resto - segunda),
    ],
  );
}

/// Cor média da região central da foto (onde normalmente está o animal).
Future<String> _pelagem(Uint8List bytes) async {
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 32, targetHeight: 32);
    final img = (await codec.getNextFrame()).image;
    final dados = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
    if (dados == null) return 'caramelo';
    var r = 0, g = 0, b = 0, n = 0;
    for (var y = 8; y < 24; y++) {
      for (var x = 8; x < 24; x++) {
        final i = (y * 32 + x) * 4;
        r += dados.getUint8(i); g += dados.getUint8(i + 1); b += dados.getUint8(i + 2); n++;
      }
    }
    r ~/= n; g ~/= n; b ~/= n;
    final brilho = (r + g + b) / 3;
    if (brilho > 185) return 'clara';
    if (brilho < 70) return 'escura';
    if (r - b > 45 && r > g) return brilho > 120 ? 'caramelo' : 'marrom';
    return 'cinza';
  } catch (_) {
    return 'caramelo';
  }
}

// ------------------------------------------------------------ correspondência

class Correspondencia {
  const Correspondencia(this.pontos, this.motivos, this.distanciaKm);
  final int pontos; // 0 a 100
  final List<String> motivos;
  final double? distanciaKm;
}

const limiteCorrespondencia = 60;

String _normalizar(String? t) => (t ?? '').toLowerCase()
    .replaceAll(RegExp('[áàâã]'), 'a').replaceAll(RegExp('[éê]'), 'e').replaceAll('í', 'i')
    .replaceAll(RegExp('[óôõ]'), 'o').replaceAll('ú', 'u').replaceAll('ç', 'c')
    .replaceAll(RegExp(r'\(.*?\)'), '').trim();

double distanciaKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double g) => g * math.pi / 180;
  final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
  final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
  return 2 * r * math.asin(math.sqrt(a));
}

/// Compara dois alertas (em JSON). Só compara o mesmo tipo de animal.
Correspondencia compararAlertas(Map<String, dynamic> a, Map<String, dynamic> b) {
  if (a['pet_type'] != b['pet_type']) return const Correspondencia(0, [], null);
  var pontos = 20; // mesmo tipo de animal
  final motivos = <String>[a['pet_type'] == 'cat' ? 'Também é um gato' : a['pet_type'] == 'dog' ? 'Também é um cachorro' : 'Mesmo tipo de animal'];

  final ra = _normalizar(a['breed'] as String?), rb = _normalizar(b['breed'] as String?);
  if (ra.isNotEmpty && ra == rb) {
    pontos += 40;
    motivos.add('Mesma raça: ${b['breed']}');
  } else if (ra.isNotEmpty && rb.isNotEmpty && ra.split(' ').toSet().intersection(rb.split(' ').toSet()).any((p) => p.length > 3)) {
    pontos += 25;
    motivos.add('Raça parecida');
  }

  double? km;
  if (a['latitude'] != null && b['latitude'] != null) {
    km = distanciaKm((a['latitude'] as num).toDouble(), (a['longitude'] as num).toDouble(), (b['latitude'] as num).toDouble(), (b['longitude'] as num).toDouble());
    if (km < 1.5) {
      pontos += 30;
      motivos.add('Visto a ${km.toStringAsFixed(1).replaceAll('.', ',')} km de onde sumiu');
    } else if (km < 5) {
      pontos += 18;
      motivos.add('Visto na mesma região (${km.toStringAsFixed(1).replaceAll('.', ',')} km)');
    } else if (km < 12) {
      pontos += 6;
    }
  }

  final da = DateTime.tryParse(a['lost_date'] as String? ?? ''), db = DateTime.tryParse(b['lost_date'] as String? ?? '');
  if (da != null && db != null && db.difference(da).inDays.abs() <= 10) {
    pontos += 7;
    motivos.add('Datas próximas');
  }
  return Correspondencia(math.min(pontos, 97), motivos, km);
}
