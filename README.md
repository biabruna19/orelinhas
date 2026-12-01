<h1 align="center">🐾 Orelinhas</h1>

<h3 align="center">
  <a href="https://biabruna19.github.io/orelinhas/">Abrir o app → biabruna19.github.io/orelinhas</a>
</h3>

<p align="center">
  <img src="docs/mural.webp" width="30%" alt="Mural de pets perdidos">
  <img src="docs/novo-alerta.webp" width="30%" alt="Cadastro de alerta">
  <img src="docs/login.webp" width="30%" alt="Tela de login">
</p>

## Sobre

Aplicativo para ajudar a encontrar pets perdidos. Quem perdeu um cachorro ou gato publica um alerta com foto, descrição e o último lugar onde ele foi visto; os alertas aparecem num mural e num mapa, com o contato do tutor para quem tiver notícias.

Foi o meu projeto final de curso, feito em Flutter.

## O que dá para fazer

- **Mural de alertas** com foto, raça, idade, descrição, último local, data e contato.
- **Mapa** com todos os pets perdidos marcados.
- **Criar, editar e excluir alertas**, com foto, localização no mapa ou pela posição do aparelho, e marcar como "encontrado".
- **Minha conta**: dados pessoais, endereço preenchido pelo CEP (ViaCEP) e foto de perfil.
- **Perfil público** do tutor, aberto a partir do alerta.
- **Login e cadastro** com validação, bloqueio temporário depois de 3 senhas erradas e troca de senha.

## Como testar

Use a conta de demonstração: `ana@orelinhas.com` e senha `123456`, ou toque em **Entrar com a conta de demonstração**. Também dá para criar uma conta nova.

O app roda em **modo demonstração**: não precisa de servidor nem de banco de dados. As contas, os alertas e as fotos ficam salvos só no navegador de quem está testando, e o app já vem com alguns pets de exemplo em São Paulo.

## Tecnologias

- **Flutter** e **Dart**
- **Riverpod** para o estado e **go_router** para a navegação
- **flutter_map** (OpenStreetMap) e **geolocator** para o mapa e a localização
- **ViaCEP** para o endereço
- **shared_preferences** para salvar os dados no aparelho
- **GitHub Actions** roda os testes e publica a versão web no GitHub Pages

A versão original usava o Supabase (login, banco e armazenamento das fotos). Para o app continuar funcionando sem depender de um banco online, troquei essa parte por uma camada local com as mesmas regras: as telas, as validações e o bloqueio de login continuam iguais.

## Rodando no computador

Precisa do [Flutter](https://docs.flutter.dev/get-started/install).

```bash
git clone https://github.com/biabruna19/orelinhas.git
cd orelinhas
flutter pub get
flutter run -d chrome
```

Para rodar os testes: `flutter test`.

## Organização

```
lib/
  core/            tema, rotas, validações, erros e o modo demonstração (core/demo)
  features/
    auth/          login, cadastro e senha
    home/          tela inicial
    pet_lost/      mural, mapa e cadastro de alertas
    user/          minha conta e perfil público
assets/pets/       fotos dos pets de exemplo
test/              testes das regras, validações e do modo demonstração
```

## Desenvolvido por

**Beatriz Oliveira**<br>
[GitHub](https://github.com/biabruna19) · [LinkedIn](https://www.linkedin.com/in/beatriz-oliveira-759867294/) · [E-mail](mailto:biabruna.1901@gmail.com)

Fotos dos pets de exemplo: [Pexels](https://www.pexels.com/license/) (uso livre).
