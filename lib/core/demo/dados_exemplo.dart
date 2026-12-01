/// Dados de exemplo da demonstração. Fotos dos pets: Pexels (licença livre).
const emailDemo = 'ana@orelinhas.com';
const senhaDemo = '123456';

String _resumo(String senha) {
  var h = 5381;
  for (final c in senha.codeUnits) {
    h = ((h << 5) + h + c) & 0x7fffffff;
  }
  return 'h${h.toRadixString(36)}';
}

String _diasAtras(int d, [int h = 0]) => DateTime.now().subtract(Duration(days: d, hours: h)).toIso8601String();

Map<String, dynamic> _perfil(String id, String nome, String email, String fone, String bairro, String cep, String rua, String numero) => {
      'id': id,
      'name': nome,
      'email': email,
      'phone': fone,
      'location': '$bairro, São Paulo - SP',
      'cep': cep,
      'street': rua,
      'number': numero,
      'district': bairro,
      'city': 'São Paulo',
      'state': 'SP',
      'created_at': _diasAtras(60),
    };

Map<String, dynamic> _alerta(String id, String dono, String nome, String tipo, String raca, String idade, String desc, String local,
        double lat, double lng, int dias, String fone, String foto, {String status = 'active', String kind = 'lost'}) =>
    {
      'id': id,
      'user_id': dono,
      'pet_name': nome,
      'pet_type': tipo,
      'breed': raca,
      'age': idade,
      'description': desc,
      'last_location': local,
      'latitude': lat,
      'longitude': lng,
      'lost_date': _diasAtras(dias),
      'contact': fone,
      'image_url': 'asset:assets/pets/$foto.webp',
      'status': status,
      'kind': kind,
      'created_at': _diasAtras(dias, -2),
    };

Map<String, dynamic> dadosIniciais() => {
      'sessao': null,
      'usuarios': [
        {'id': 'u-ana', 'email': emailDemo, 'senha': _resumo(senhaDemo), 'nome': 'Ana Souza'},
        {'id': 'u-carlos', 'email': 'carlos@exemplo.com', 'senha': _resumo('123456'), 'nome': 'Carlos Lima'},
        {'id': 'u-julia', 'email': 'julia@exemplo.com', 'senha': _resumo('123456'), 'nome': 'Júlia Martins'},
      ],
      'perfis': [
        _perfil('u-ana', 'Ana Souza', emailDemo, '11987654321', 'Pinheiros', '05422-000', 'Rua dos Pinheiros', '850'),
        _perfil('u-carlos', 'Carlos Lima', 'carlos@exemplo.com', '11976543210', 'Vila Mariana', '04101-000', 'Rua Domingos de Morais', '1200'),
        _perfil('u-julia', 'Júlia Martins', 'julia@exemplo.com', '11965432109', 'Mooca', '03104-000', 'Rua da Mooca', '410'),
      ],
      'alertas': [
        _alerta('a1', 'u-ana', 'Mel', 'dog', 'Golden Retriever', '4 anos', 'Muito dócil, usa coleira vermelha com plaquinha. Assusta com barulho de moto.',
            'Praça Benedito Calixto, Pinheiros', -23.5587, -46.6826, 2, '11987654321', 'mel'),
        _alerta('a2', 'u-carlos', 'Paçoca', 'dog', 'Vira-lata caramelo', '2 anos', 'Orelhas caídas e uma mancha branca no peito. Atende pelo nome.',
            'Parque do Ibirapuera, portão 3', -23.5874, -46.6576, 1, '11976543210', 'pacoca'),
        _alerta('a3', 'u-julia', 'Laranjinha', 'cat', 'Sem raça definida', '3 anos', 'Gato laranja, castrado, sem coleira. Saiu pela janela do 2º andar.',
            'Rua da Mooca, perto do nº 400', -23.5555, -46.5989, 3, '11965432109', 'laranjinha'),
        _alerta('a4', 'u-carlos', 'Feijão', 'dog', 'Pug', '6 anos', 'Pug preto, um pouco acima do peso, respira alto. Precisa de remédio diário.',
            'Metrô Vila Mariana', -23.5891, -46.6346, 5, '11976543210', 'feijao'),
        _alerta('a5', 'u-ana', 'Tigrinho', 'cat', 'Sem raça definida', '1 ano', 'Rajado cinza, muito curioso, tem uma pontinha da orelha cortada.',
            'Rua Teodoro Sampaio, 1500', -23.5615, -46.6853, 6, '11987654321', 'tigrinho'),
        _alerta('a6', 'u-julia', 'Nina', 'cat', 'Sem raça definida', '2 anos', 'Gata laranja e branca, usa bandana vermelha. Muito medrosa.',
            'Parque da Juventude, Santana', -23.5056, -46.6252, 8, '11965432109', 'nina'),
        _alerta('a7', 'u-carlos', 'Bob', 'dog', 'Beagle mestiço', '5 anos', 'Encontrado! Obrigado a todos que compartilharam.',
            'Avenida Paulista, 1000', -23.5654, -46.6517, 15, '11976543210', 'bob', status: 'resolved'),
        _alerta('a8', 'u-julia', 'Luna', 'cat', 'Sem raça definida', '4 anos', 'Gata branca com manchas cinza nas costas e no rabo.',
            'Rua Augusta, altura do 2000', -23.5594, -46.6631, 4, '11965432109', 'luna'),
        // Pet encontrado na rua: a IA reconhece que pode ser a Mel da Ana
        _alerta('a9', 'u-carlos', 'Cachorro dourado', 'dog', 'Golden Retriever', 'Adulto',
            'Encontrei deitado na calçada, com bandana vermelha e muito manso. Está comigo em casa.',
            'Rua Fradique Coutinho, 1100, Pinheiros', -23.5612, -46.6889, 1, '11976543210', 'encontrado-golden', kind: 'found'),
      ],
    };
