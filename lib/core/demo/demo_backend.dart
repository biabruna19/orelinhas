import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'dados_exemplo.dart';
import 'ia_demo.dart';

/// Modo demonstração: substitui o Supabase por dados salvos no próprio
/// aparelho (no navegador, o localStorage). Assim o app roda inteiro no
/// GitHub Pages, sem servidor e sem banco de dados.
class DemoBackend {
  DemoBackend._();
  static final instance = DemoBackend._();

  static const _chave = 'orelinhas_demo_v1';
  late SharedPreferences _prefs;
  Map<String, dynamic> _db = {};

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final salvo = _prefs.getString(_chave);
    _db = salvo != null ? jsonDecode(salvo) as Map<String, dynamic> : _novo();
    _db.putIfAbsent('tentativas', () => <String, dynamic>{});
    _db.putIfAbsent('avisos', () => <dynamic>[]);
    // o app sempre começa na tela de login: a sessão não continua de uma visita para outra
    _db['sessao'] = null;
    await _salvar();
  }

  // passa pelo JSON para todos os mapas ficarem do tipo Map<String, dynamic>
  static Map<String, dynamic> _novo() {
    final db = jsonDecode(jsonEncode(dadosIniciais())) as Map<String, dynamic>;
    db['avisos'] = <dynamic>[];
    // a IA já roda sobre os alertas de exemplo (gera o aviso da Mel)
    final b = DemoBackend._();
    b._db = db;
    for (final a in b._alertas.where((x) => x['kind'] == 'found').toList()) {
      b._gerarAvisos(a, criado: DateTime.parse(a['created_at'] as String));
    }
    return db;
  }

  Future<void> _salvar() => _prefs.setString(_chave, jsonEncode(_db));

  /// Volta para os dados de exemplo (usado no teste e pelo botão do perfil).
  Future<void> restaurar() async {
    _db = _novo();
    _db['tentativas'] = <String, dynamic>{};
    await _salvar();
  }

  Future<T> _rede<T>(T Function() fn) async {
    // pequena espera para a interface mostrar o carregamento, como numa API
    await Future<void>.delayed(const Duration(milliseconds: 250));
    return fn();
  }

  // ------------------------------------------------------------ contas
  List<Map<String, dynamic>> get _usuarios => (_db['usuarios'] as List).cast<Map<String, dynamic>>();
  List<Map<String, dynamic>> get _perfis => (_db['perfis'] as List).cast<Map<String, dynamic>>();
  List<Map<String, dynamic>> get _alertas => (_db['alertas'] as List).cast<Map<String, dynamic>>();

  String? get sessaoId => _db['sessao'] as String?;
  Map<String, dynamic>? get usuarioAtual => sessaoId == null ? null : _usuarios.where((u) => u['id'] == sessaoId).firstOrNull;

  static String resumo(String senha) {
    var h = 5381;
    for (final c in senha.codeUnits) {
      h = ((h << 5) + h + c) & 0x7fffffff;
    }
    return 'h${h.toRadixString(36)}';
  }

  Future<void> cadastrar({required String email, required String senha, required String nome, required String telefone, required String local}) {
    return _rede(() async {
      final e = email.trim().toLowerCase();
      if (_usuarios.any((u) => u['email'] == e)) throw DemoErro('user already exists');
      if (senha.length < 6) throw DemoErro('password is too short');
      final id = 'u${DateTime.now().millisecondsSinceEpoch}';
      _usuarios.add({'id': id, 'email': e, 'senha': resumo(senha), 'nome': nome});
      _perfis.add({
        'id': id, 'name': nome, 'email': e, 'phone': telefone, 'location': local,
        'created_at': DateTime.now().toIso8601String(),
      });
      // na demonstração não há e-mail de confirmação: a conta já entra logada
      _db['sessao'] = id;
      await _salvar();
    });
  }

  Future<void> entrar(String email, String senha) {
    return _rede(() async {
      final e = email.trim().toLowerCase();
      final u = _usuarios.where((x) => x['email'] == e).firstOrNull;
      if (u == null || u['senha'] != resumo(senha)) throw DemoErro('invalid login credentials');
      _db['sessao'] = u['id'];
      await _salvar();
    });
  }

  Future<void> entrarComoDemo() => entrar(emailDemo, senhaDemo);

  Future<void> sair() async {
    _db['sessao'] = null;
    await _salvar();
  }

  Future<void> trocarSenha(String nova) {
    return _rede(() async {
      final u = usuarioAtual;
      if (u == null) throw DemoErro('not logged in');
      u['senha'] = resumo(nova);
      await _salvar();
    });
  }

  Future<void> excluirConta() {
    return _rede(() async {
      final id = sessaoId;
      _usuarios.removeWhere((u) => u['id'] == id);
      _perfis.removeWhere((p) => p['id'] == id);
      _alertas.removeWhere((a) => a['user_id'] == id);
      _db['sessao'] = null;
      await _salvar();
    });
  }

  // Bloqueio após 3 tentativas erradas (mesma regra da versão com banco)
  Map<String, dynamic> statusBloqueio(String email) {
    final t = (_db['tentativas'] as Map)[email.trim().toLowerCase()] as Map?;
    final ate = t?['bloqueado_ate'] as int? ?? 0;
    final agora = DateTime.now().millisecondsSinceEpoch;
    return {
      'is_locked': ate > agora,
      'remaining_seconds': ate > agora ? ((ate - agora) / 1000).ceil() : 0,
      'attempts_count': t?['falhas'] ?? 0,
    };
  }

  Future<void> registrarTentativa(String email, bool sucesso) async {
    final mapa = _db['tentativas'] as Map;
    final e = email.trim().toLowerCase();
    if (sucesso) {
      mapa.remove(e);
    } else {
      final t = Map<String, dynamic>.from((mapa[e] as Map?) ?? {'falhas': 0});
      t['falhas'] = (t['falhas'] as int) + 1;
      if (t['falhas'] >= 3) {
        t['bloqueado_ate'] = DateTime.now().add(const Duration(minutes: 15)).millisecondsSinceEpoch;
        t['falhas'] = 0;
      }
      mapa[e] = t;
    }
    await _salvar();
  }

  // ------------------------------------------------------------ perfis
  Future<Map<String, dynamic>> perfil(String id) => _rede(() {
        final p = _perfis.where((x) => x['id'] == id).firstOrNull;
        if (p == null) throw DemoErro('profile not found');
        return Map<String, dynamic>.from(p);
      });

  Future<void> salvarPerfil(Map<String, dynamic> dados) => _rede(() async {
        final i = _perfis.indexWhere((x) => x['id'] == dados['id']);
        if (i < 0) throw DemoErro('profile not found');
        _perfis[i] = {..._perfis[i], ...dados, 'updated_at': DateTime.now().toIso8601String()};
        await _salvar();
      });

  // ------------------------------------------------------------ alertas
  Future<List<Map<String, dynamic>>> alertas({String? doUsuario, bool soAtivos = false}) => _rede(() {
        final lista = _alertas
            .where((a) => (doUsuario == null || a['user_id'] == doUsuario) && (!soAtivos || a['status'] == 'active'))
            .map(Map<String, dynamic>.from)
            .toList()
          ..sort((a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String));
        return lista;
      });

  Future<void> criarAlerta(Map<String, dynamic> dados) => _rede(() async {
        final novo = {
          ...dados,
          'id': 'a${DateTime.now().millisecondsSinceEpoch}',
          'created_at': DateTime.now().toIso8601String(),
          'status': dados['status'] ?? 'active',
          'kind': dados['kind'] ?? 'lost',
        };
        _alertas.add(novo);
        _gerarAvisos(novo);
        await _salvar();
      });

  // ------------------------------------------------------------ avisos da IA
  List<Map<String, dynamic>> get _avisos => (_db['avisos'] as List).cast<Map<String, dynamic>>();

  /// Compara o alerta novo com os do "tipo oposto" (perdido x encontrado) de
  /// outras pessoas e avisa o dono do pet perdido quando a semelhança é alta.
  void _gerarAvisos(Map<String, dynamic> novo, {DateTime? criado}) {
    final encontrado = novo['kind'] == 'found';
    for (final outro in _alertas) {
      if (outro['id'] == novo['id'] || outro['user_id'] == novo['user_id'] || outro['status'] != 'active') continue;
      if ((outro['kind'] ?? 'lost') == (novo['kind'] ?? 'lost')) continue;
      final perdido = encontrado ? outro : novo;
      final achado = encontrado ? novo : outro;
      final c = compararAlertas(perdido, achado);
      if (c.pontos < limiteCorrespondencia) continue;
      if (_avisos.any((v) => v['perdido_id'] == perdido['id'] && v['encontrado_id'] == achado['id'])) continue;
      _avisos.add({
        'id': 'v${DateTime.now().microsecondsSinceEpoch}${_avisos.length}',
        'para': perdido['user_id'],
        'perdido_id': perdido['id'],
        'encontrado_id': achado['id'],
        'pontos': c.pontos,
        'motivos': c.motivos,
        'lido': false,
        'created_at': (criado ?? DateTime.now()).toIso8601String(),
      });
    }
  }

  /// Avisos do usuário logado, com os dois alertas juntos.
  Future<List<Map<String, dynamic>>> avisos() => _rede(() {
        final id = sessaoId;
        Map<String, dynamic>? alerta(String? i) => _alertas.where((a) => a['id'] == i).firstOrNull;
        Map<String, dynamic>? perfilDe(String? i) => _perfis.where((p) => p['id'] == i).firstOrNull;
        return _avisos.where((v) => v['para'] == id && v['descartado'] != true).map((v) {
          final achado = alerta(v['encontrado_id'] as String?);
          return {
            ...v,
            'perdido': alerta(v['perdido_id'] as String?),
            'encontrado': achado,
            'quem_encontrou': perfilDe(achado?['user_id'] as String?)?['name'],
          };
        }).where((v) => v['perdido'] != null && v['encontrado'] != null).toList()
          ..sort((a, b) => (b['created_at'] as String).compareTo(a['created_at'] as String));
      });

  int get avisosNaoLidos => _avisos.where((v) => v['para'] == sessaoId && v['lido'] != true && v['descartado'] != true).length;

  Future<void> marcarAvisosLidos() async {
    for (final v in _avisos.where((v) => v['para'] == sessaoId)) {
      v['lido'] = true;
    }
    await _salvar();
  }

  Future<void> descartarAviso(String id) async {
    for (final v in _avisos.where((v) => v['id'] == id)) {
      v['descartado'] = true;
    }
    await _salvar();
  }

  Future<void> atualizarAlerta(String id, String userId, Map<String, dynamic> dados) => _rede(() async {
        final i = _alertas.indexWhere((a) => a['id'] == id && a['user_id'] == userId);
        if (i < 0) throw DemoErro('alert not found');
        _alertas[i] = {..._alertas[i], ...dados, 'id': id, 'user_id': userId};
        await _salvar();
      });

  Future<void> excluirAlerta(String id, String userId) => _rede(() async {
        _alertas.removeWhere((a) => a['id'] == id && a['user_id'] == userId);
        _avisos.removeWhere((v) => v['perdido_id'] == id || v['encontrado_id'] == id);
        await _salvar();
      });
}

class DemoErro implements Exception {
  const DemoErro(this.message);
  final String message;
  @override
  String toString() => message;
}
