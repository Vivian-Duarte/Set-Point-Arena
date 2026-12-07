# 🎾Set Point Arena

**Sistema Web para Agendamento de Quadras de Tênis**

Trabalho Prático da disciplina **CSI405 – Gerência de Projetos de Software** (UFOP · ICEA · DECSI · Semestre 2026/2).

O projeto reúne o **planejamento e o acompanhamento** do desenvolvimento de um sistema web em Flutter para agendamento de quadras de tênis, com a Estrutura Analítica do Projeto (EAP) organizada em entregas e pacotes de trabalho (documentação, desenvolvimento, testes e entrega final), e o **código-fonte** da aplicação.

## Sobre o sistema

O Set Point Arena permite que espaços que alugam quadras de tênis organizem seus horários de forma digital.

**Cliente**
- Consulta as quadras e os horários ocupados
- Agenda um horário de 1 hora, sem criar conta ou fazer login, informando nome completo e telefone
- Pode ter no máximo 2 agendamentos ativos por dia (identificado pelo telefone)
- Cancela agendamentos, liberando o horário
- Consulta a previsão do tempo (API Open-Meteo)

**Proprietário**
- Faz login (autenticação por token)
- Cadastra, atualiza e gerencia as quadras e sua disponibilidade
- Consulta os agendamentos com filtros por data e período
- Gera relatórios de locações por período, identificando os respectivos clientes

**Regras de negócio:** confirmação automática do agendamento, bloqueio de conflitos na mesma quadra e horário, bloqueio de datas passadas e de quadras inativas, validação e padronização de telefone. Os agendamentos possuem duração de 1 hora e são restritos aos cinco horários oficiais:

| Horário inicial | Horário final |
| :-- | :-- |
| 08:00 | 09:00 |
| 09:30 | 10:30 |
| 15:00 | 16:00 |
| 17:00 | 18:00 |
| 18:30 | 19:30 |

## Tecnologias

| Camada | Tecnologia |
| :-- | :-- |
| Frontend | Flutter e Dart (aplicação web) |
| Backend | Python 3.12, Django 5.2 LTS e Django REST Framework |
| Banco de dados | SQLite (desenvolvimento), com suporte a PostgreSQL |
| Integração externa | API Open-Meteo |
| Integração contínua | GitHub Actions |

## Estrutura do repositório

```
.
├── backend/      # API REST (Django + Django REST Framework)
├── lib/          # Código-fonte da aplicação Flutter
├── assets/       # Recursos visuais da aplicação
├── web/          # Configurações da aplicação Web
├── test/         # Testes automatizados do Flutter
├── cypress/      # Testes automatizados de interface
├── docs/         # Documentação do projeto
├── .github/      # Workflows de integração contínua
├── pubspec.yaml  # Dependências do Flutter
└── package.json  # Dependências e scripts do Cypress
```

## Documentação do projeto

Os artefatos de gerenciamento estão na pasta [`docs/`](docs/):

| Artefato | Arquivo |
| :-- | :-- |
| Documento de Visão | [`Documento de Visão`](docs/documento-visao.md) |
| Gerenciamento do Tempo / Cronograma | [`Cronograma`](docs/cronograma.md) |
| Gerenciamento de Custos | [`Gerenciamento de Custos`](docs/custos.md) |
| Gerenciamento de Riscos | [`Gerenciamento de Riscos`](docs/riscos.md) |
| Plano de Gerenciamento da Qualidade | [`Plano de Gerenciamento da Qualidade`](docs/qualidade.md) |
| Estrutura Analítica do Projeto (EAP) | [`Estrutura Analítica do Projeto (EAP)`](docs/eap.md) |
| Relatório final | [`Relatório Final`](docs/relatorio.md) |

## Backend — Django REST Framework

O backend utiliza Python 3.12, Django 5.2 LTS, Django REST Framework e SQLite para desenvolvimento.

### 1. Criar o ambiente virtual

Na raiz do projeto:

```powershell
py -3.12 -m venv backend\.venv
```

### 2. Ativar o ambiente virtual

```powershell
.\backend\.venv\Scripts\Activate.ps1
```

### 3. Instalar as dependências

```powershell
python -m pip install -r backend\requirements.txt
```

### 4. Configurar as variáveis de ambiente

```powershell
Copy-Item backend\.env.example backend\.env
```

Gere uma chave secreta:

```powershell
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

Substitua o valor de `SECRET_KEY` no arquivo `backend/.env` pela chave gerada.

O arquivo `.env` é local e não deve ser enviado ao GitHub.

### 5. Preparar o banco de dados

```powershell
cd backend
python manage.py check
python manage.py migrate
```

O SQLite será criado localmente. O arquivo `db.sqlite3` não deve ser versionado.

### 6. Executar os testes

```powershell
python manage.py test
```

### 7. Iniciar o servidor

```powershell
python manage.py runserver
```

- Servidor: http://127.0.0.1:8000/
- Administração: http://127.0.0.1:8000/admin/

Para encerrar, pressione `Ctrl+C`.

O servidor `runserver` deve ser utilizado apenas para desenvolvimento.

## Frontend — Flutter Web

Com o [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e o backend em execução, abra outro terminal na raiz do projeto.

### 1. Instalar as dependências

```powershell
flutter pub get
```

### 2. Executar a aplicação

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000/api
```

### 3. Executar as verificações utilizadas no CI

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --release
```
## Integração contínua

Três fluxos do GitHub Actions validam as alterações:

| Fluxo | Quando roda | O que verifica |
| :-- | :-- | :-- |
| `backend-ci.yml` | Pull Request para `develop` ou `main`; execução manual | Dependências, `manage.py check`, migrações pendentes, aplicação de migrations e testes com PostgreSQL |
| `flutter-ci.yml` | Pull Request ou push para `develop` ou `main`; execução manual | Dependências, formatação Dart, `flutter analyze`, `flutter test` e build Web em modo release |
| `e2e-cypress.yml` | Pull Request ou push para `develop` ou `main`; execução manual | Build Flutter Web e testes automatizados de interface com Cypress |

## Fluxo de trabalho com Git

| Branch | Finalidade |
| :-- | :-- |
| `main` | Versão consolidada do sistema |
| `develop` | Integração das funcionalidades |
| Branches específicas | Funcionalidades, correções e atividades individuais |

As alterações são integradas por **Pull Requests**, que disparam o CI antes da incorporação do código. Arquivos locais e sensíveis (`.env`, `db.sqlite3`, ambientes virtuais) são ignorados pelo `.gitignore`; o `.env.example` serve de modelo de configuração.

## Equipe

| Integrante | Papel |
| :-- | :-- |
| Christiane Barros Giestas Soares | Dev front-end |
| Nicholas Arthur Guimarães Andrade | Dev front-end |
| Vívian Evelyn Duarte | Dev back-end e CI/CD |
| Ivyna Alves Santos Magalhães | Dev back-end |
| Milton Paulo de Magalhães Júnior | Dev back-end |
