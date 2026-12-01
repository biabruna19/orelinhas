import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/demo/demo_backend.dart';
import '../../../core/exceptions/app_exceptions.dart';
import '../../../core/exceptions/error_mapper.dart';
import '../../../core/logger/app_logger.dart';
import '../../auth/data/auth_repository.dart';
import '../domain/profile_entity.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository(DemoBackend.instance, ref.read(authRepositoryProvider));
});

class ProfileRepository {
  ProfileRepository(this._db, this._auth);
  final DemoBackend _db;
  final AuthRepository _auth;
  final _logger = AppLogger.category('ProfileRepository');

  Future<ProfileEntity> getProfile(String id) async {
    try {
      return ProfileEntity.fromJson(await _db.perfil(id));
    } catch (e, st) {
      _logger.e('Falha ao obter perfil.', error: e, stackTrace: st, context: {'userId': id});
      throw AppErrorMapper.map(e, st);
    }
  }

  Future<void> updateProfile(ProfileEntity profile) async {
    // validação de negócio também no repositório (defesa em profundidade)
    final validationError = profile.validate();
    if (validationError != null) throw ValidationException(validationError);
    try {
      await _db.salvarPerfil(profile.toJson());
    } catch (e, st) {
      _logger.e('Falha ao atualizar perfil.', error: e, stackTrace: st, context: {'userId': profile.id});
      throw AppErrorMapper.map(e, st);
    }
  }

  Future<void> deleteAccount() => _auth.deleteAccount();
}
