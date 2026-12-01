import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/demo/demo_backend.dart';
import '../../../core/exceptions/error_mapper.dart';
import '../../../core/logger/app_logger.dart';

/// Eventos de sessão (mesmos nomes usados antes com o Supabase).
enum AuthChangeEvent { initialSession, signedIn, signedOut, passwordRecovery, userUpdated }

/// Usuário logado na demonstração.
class AppUser {
  const AppUser({required this.id, required this.email, this.userMetadata = const {}, this.emailConfirmedAt});
  final String id;
  final String email;
  final Map<String, dynamic> userMetadata;
  final String? emailConfirmedAt;
}

class AppAuthState {
  const AppAuthState(this.event, this.session);
  final AuthChangeEvent event;
  final AppUser? session;
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(DemoBackend.instance));

class AuthRepository {
  AuthRepository(this._db);
  final DemoBackend _db;
  final _logger = AppLogger.category('AuthRepository');
  static final _eventos = StreamController<AppAuthState>.broadcast();

  void _avisar(AuthChangeEvent e) => _eventos.add(AppAuthState(e, currentUser));

  Stream<AppAuthState> get authStateChanges async* {
    yield AppAuthState(AuthChangeEvent.initialSession, currentUser);
    yield* _eventos.stream;
  }

  AppUser? get currentUser {
    final u = _db.usuarioAtual;
    if (u == null) return null;
    return AppUser(
      id: u['id'] as String,
      email: u['email'] as String,
      userMetadata: {'name': u['nome']},
      emailConfirmedAt: 'demo',
    );
  }

  Future<T> _executar<T>(String acao, Future<T> Function() fn) async {
    try {
      return await fn();
    } catch (e, st) {
      _logger.e('Falha em $acao.', error: e, stackTrace: st);
      throw AppErrorMapper.map(e, st);
    }
  }

  Future<void> signUp({required String email, required String password, required String name, required String phone, required String location}) =>
      _executar('cadastro', () async {
        await _db.cadastrar(email: email, senha: password, nome: name, telefone: phone, local: location);
        _avisar(AuthChangeEvent.signedIn);
      });

  Future<void> signInWithEmail(String email, String password) => _executar('login', () async {
        await _db.entrar(email, password);
        _avisar(AuthChangeEvent.signedIn);
      });

  Future<Map<String, dynamic>> checkLock(String email) async => _db.statusBloqueio(email);

  Future<void> registerAttempt(String email, bool isSuccess) => _db.registrarTentativa(email, isSuccess);

  /// Sem Google na demonstração: entra com a conta de exemplo.
  Future<void> signInWithGoogle() => _executar('login de demonstração', () async {
        await _db.entrarComoDemo();
        _avisar(AuthChangeEvent.signedIn);
      });

  /// Na demonstração não há envio de e-mail; a tela mostra a mensagem de sucesso.
  Future<void> sendPasswordReset(String email) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
  }

  Future<void> updatePassword(String newPassword) => _executar('troca de senha', () async {
        await _db.trocarSenha(newPassword);
        _avisar(AuthChangeEvent.userUpdated);
      });

  Future<void> signOut() => _executar('saída', () async {
        await _db.sair();
        _avisar(AuthChangeEvent.signedOut);
      });

  Future<void> deleteAccount() => _executar('exclusão de conta', () async {
        await _db.excluirConta();
        _avisar(AuthChangeEvent.signedOut);
      });
}
