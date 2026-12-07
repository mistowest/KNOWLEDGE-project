# KNOWLEDGE

Aplicação desktop de base de conhecimento pessoal, desenvolvida para a atividade acadêmica de CRUD integrado a uma API própria.

## Tecnologias

- Flutter / Dart (interface desktop)
- API REST em Dart com Shelf
- SQLite
- HTTP + JSON
- Editor de artigos em Markdown

## Funcionalidades

O projeto possui três módulos com CRUD completo:

1. **Artigos** — título, conteúdo Markdown e categoria.
2. **Categorias** — nome e descrição.
3. **Referências** — título, URL, descrição e artigo relacionado.

Os dados são persistidos em SQLite. A interface Flutter realiza todas as operações por HTTP contra a API local; não acessa o banco diretamente.

## Requisitos

- Flutter stable instalado
- SDK Dart compatível com a versão indicada em `pubspec.yaml`
- Ambiente desktop Flutter habilitado (Linux ou Windows)

### Linux (Fedora)

Para compilar aplicações Flutter Linux no Fedora, instale as dependências do desktop e do SQLite: `sudo dnf install clang cmake ninja-build pkgconf-pkg-config gtk3-devel sqlite-devel`.

## Executar

Na raiz do projeto:

```bash
flutter pub get
flutter run
```

O Flutter inicia a interface e, automaticamente, o servidor HTTP Dart local. Não é necessário abrir um segundo terminal nem iniciar a API manualmente.

A configuração versionada desta entrega é para Linux desktop. Para adicionar Windows ao projeto usando o Flutter SDK em uma máquina Windows, gere a plataforma com `flutter create --platforms=windows .` e execute:

```powershell
flutter run -d windows
```

## Banco de dados

O SQLite é criado automaticamente no diretório de dados da aplicação do sistema operacional. As tabelas e índices são inicializados na primeira execução.

## API REST

A API é iniciada pela aplicação em uma porta local dinâmica, vinculada somente a loopback.

| Método | Rota | Operação |
|---|---|---|
| GET | /api/articles | Listar artigos |
| GET | /api/articles/{id} | Consultar artigo |
| POST | /api/articles | Criar artigo |
| PUT | /api/articles/{id} | Atualizar artigo |
| DELETE | /api/articles/{id} | Excluir artigo |
| GET/POST | /api/categories | Listar / criar categorias |
| GET/PUT/DELETE | /api/categories/{id} | Consultar / atualizar / excluir categoria |
| GET/POST | /api/references | Listar / criar referências |
| GET/PUT/DELETE | /api/references/{id} | Consultar / atualizar / excluir referência |

## Estrutura

```text
lib/
  backend/       API REST e persistência SQLite
  core/          Cliente HTTP
  screens/       Interface desktop
  main.dart      Inicialização da aplicação
```

## Integrantes

- Desenvolvedor: Misto West

## Observação acadêmica

A aplicação utiliza comunicação HTTP real entre o frontend e a API desenvolvida pelo grupo. O fato de ambos serem iniciados pelo mesmo comando não elimina a separação cliente-servidor: as telas consomem endpoints REST e a API é responsável pelo acesso ao SQLite.
