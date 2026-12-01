import 'package:flutter_test/flutter_test.dart';
import 'package:orelinhas/core/demo/dados_exemplo.dart';
import 'package:orelinhas/core/demo/demo_backend.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  final db = DemoBackend.instance;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await db.init();
    await db.restaurar();
  });

  test('vem com alertas de exemplo, só os ativos no feed', () async {
    final todos = await db.alertas();
    final ativos = await db.alertas(soAtivos: true);
    expect(todos.length, 8);
    expect(ativos.length, 7);
  });

  test('login com a conta de demonstração', () async {
    await db.entrar(emailDemo, senhaDemo);
    expect(db.usuarioAtual?['email'], emailDemo);
    await db.sair();
    expect(db.usuarioAtual, isNull);
  });

  test('senha errada e bloqueio após 3 tentativas', () async {
    expect(() => db.entrar(emailDemo, 'errada'), throwsA(isA<DemoErro>()));
    for (var i = 0; i < 3; i++) {
      await db.registrarTentativa(emailDemo, false);
    }
    expect(db.statusBloqueio(emailDemo)['is_locked'], isTrue);
  });

  test('cadastro cria perfil e já entra', () async {
    await db.cadastrar(email: 'nova@teste.com', senha: '123456', nome: 'Nova', telefone: '11999990000', local: 'São Paulo');
    final perfil = await db.perfil(db.sessaoId!);
    expect(perfil['name'], 'Nova');
    expect(() => db.cadastrar(email: 'nova@teste.com', senha: '123456', nome: 'X', telefone: '1', local: 'Y'), throwsA(isA<DemoErro>()));
  });

  test('criar, editar, resolver e excluir alerta só do próprio usuário', () async {
    await db.entrar(emailDemo, senhaDemo);
    final id = db.sessaoId!;
    await db.criarAlerta({'user_id': id, 'pet_name': 'Teste', 'pet_type': 'dog', 'description': 'x', 'last_location': 'y', 'contact': '1'});
    var meus = await db.alertas(doUsuario: id);
    final novo = meus.firstWhere((a) => a['pet_name'] == 'Teste');
    await db.atualizarAlerta(novo['id'], id, {'status': 'resolved'});
    meus = await db.alertas(doUsuario: id);
    expect(meus.firstWhere((a) => a['id'] == novo['id'])['status'], 'resolved');
    // alerta de outra pessoa não pode ser alterado
    expect(() => db.atualizarAlerta('a2', id, {'status': 'resolved'}), throwsA(isA<DemoErro>()));
    await db.excluirAlerta(novo['id'], id);
    expect((await db.alertas(doUsuario: id)).any((a) => a['id'] == novo['id']), isFalse);
  });

  test('ao abrir o app de novo, começa deslogado (tela de login)', () async {
    await db.entrar(emailDemo, senhaDemo);
    expect(db.usuarioAtual, isNotNull);
    await db.init();
    expect(db.usuarioAtual, isNull);
  });
}
