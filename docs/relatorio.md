# Relatório Final

**Set Point Arena - Sistema Web para Agendamento de Quadras de Tênis**

Universidade Federal de Ouro Preto (UFOP) · ICEA · DECSI
Disciplina CSI405 — Gerência de Projetos de Software · Professor Igor Muzetti Pereira · Semestre 2026/2

**Repositório no GitHub:** https://github.com/Vivian-Duarte/Set-Point-Arena

**Integrantes do grupo:** 	Christiane Barros Giestas Soares,
Ivyna Alves Santos Magalhães,
Milton Paulo de Magalhães Júnior,
Nicholas Arthur Guimarães Andrade,
Vívian Evelyn Duarte


---

## 1. Introdução

### 1.1 Contexto

O agendamento de quadras esportivas costuma depender de contatos informais e de controles manuais, o que favorece conflitos de horário, reservas perdidas e pouca clareza para o cliente sobre o que está disponível. Para os proprietários, isso significa dificuldade em organizar a recepção e em acompanhar a ocupação das quadras.

Este trabalho propõe o **Set Point Arena**, um sistema web para agendamento de quadras de tênis. O sistema atende dois perfis: o **cliente**, que consulta quadras e horários e agenda ou cancela uma reserva de 1 hora sem precisar de conta ou login, informando nome completo e telefone; e o **proprietário do espaço**, que faz login, cadastra e gerencia as quadras, as disponibiliza para agendamento e consulta as locações realizadas por data e período.

### 1.2 Objetivo do trabalho

O objetivo foi aplicar conceitos de gerência de projetos de software, com base no Guia PMBOK, para **definir, organizar, estimar e acompanhar** o desenvolvimento do sistema, produzindo os artefatos de planejamento exigidos e construindo a aplicação web em Flutter. O planejamento foi tratado como um processo iterativo: os documentos foram detalhados e refinados conforme o grupo obteve mais informações ao longo do projeto (elaboração progressiva).

### 1.3 Premissas adotadas

As principais premissas, declaradas nos artefatos, foram:

- Equipe de 5 integrantes, com disponibilidade de 4 horas diárias cada (20 horas-pessoa por dia).
- Custo econômico de R$ 15,00 por hora de trabalho e reserva de contingência de 10%.
- Banco de dados e hospedagem em planos gratuitos, sem custo financeiro real de infraestrutura.
- Cliente identificado pelo telefone para controle do limite de dois agendamentos por dia.
- Inclusão da consulta de previsão do tempo (API Open-Meteo) como funcionalidade complementar, coerente com o contexto do sistema.
- Desenvolvimento em ciclo ágil, com quatro Sprints, e prazo final em 06/12/2026.

### 1.4 Organização do relatório

A seção 2 apresenta a equipe e seus papéis. A seção 3 detalha os artefatos entregáveis. As seções 4 a 8 descrevem o sistema desenvolvido, as tecnologias, a qualidade e o gerenciamento da configuração. A seção 9 traz as conclusões e os aprendizados do grupo, e a seção 10, o repositório.

## 2. Equipe e papéis

| Integrante | Papel | Principais responsabilidades |
| :-- | :-- | :-- |
| Christiane Barros Giestas Soares | Desenvolvedora front-end | Construção das interfaces em Flutter; redação e revisão do relatório final |
| Nicholas Arthur Guimarães Andrade | Desenvolvedor front-end | Interfaces em Flutter; documento de gerenciamento de custos (premissas, estimativas e orçamento); relatório final |
| Vívian Evelyn Duarte | Desenvolvedora de base, back-end e CI/CD | Estrutura inicial que sustentou o desenvolvimento do sistema; back-end; pipelines de integração contínua; plano de gerenciamento de riscos; relatório final |
| Ivyna Alves Santos Magalhães | Desenvolvedora back-end | Back-end, incluindo funcionalidade adicional da API; documento de visão; organização e consolidação final da documentação; relatório final |
| Milton Paulo de Magalhães Júnior | Desenvolvedor back-end | Back-end; documento de gerenciamento do tempo (Sprints, dependências e marcos); relatório final |

## 3. Artefatos

Os artefatos foram elaborados de forma integrada: o escopo definido na visão e nos requisitos orienta a EAP, a EAP sustenta o cronograma e a planilha de custos, e esses três servem de base para os planos de riscos e de qualidade.

| Artefato | O que contém | Como se integra aos demais |
| :-- | :-- | :-- |
| **Documento de Visão** [visao.md](visao.md) | Propósito do sistema, oportunidade de negócio, declaração do problema, usuários, premissas e restrições, histórias de usuário (como/quero/para) com cenários de teste em DADO/QUANDO/ENTÃO e requisitos não funcionais | Origem do escopo; as histórias e requisitos alimentam a EAP, o cronograma e a matriz de testes |
| **Documento de Requisitos** | Requisitos funcionais (consulta e gestão de quadras, agendamento com regras, cancelamento, autenticação, consulta por data e período) e não funcionais (usabilidade, desempenho, segurança, disponibilidade, carga, confiabilidade, manutenção e plataforma) | Requisitos rastreados pelos casos de teste do plano de qualidade |
| **Estrutura Analítica do Projeto (EAP)** [eap.md](eap.md) | Decomposição do trabalho em entregas e pacotes de trabalho: gerenciamento do projeto, back-end, front-end, qualidade e testes, implantação e entrega | Define o escopo que o cronograma e os custos precisam cobrir |
| **Cronograma / Gerenciamento do Tempo** [cronograma.md](cronograma.md) | Quatro Sprints entre 12/10/2026 e 03/12/2026, atividades, durações, dependências Término-Início, antecipações e esperas, caminho crítico, marcos, responsáveis e controle de mudanças, modelado no GanttProject | Cada atividade corresponde a pacotes da EAP e fornece as horas usadas nos custos |
| **Planilha / Gerenciamento de Custos** [custos.md](custos.md) | Premissas, mão de obra por atividade (R$ 15,00/hora), complementos de escopo, demais custos (ferramentas e infraestrutura gratuitas), contingência de 10% e orçamento estimado de R$ 7.326,00 sobre 444 horas-pessoa | Construída sobre o cronograma; a contingência cobre custos dos riscos |
| **Plano de Gerenciamento de Riscos** [riscos.md](riscos.md) | 15 riscos com área, classificação, probabilidade, impacto, grau, mitigação e contingência, e acompanhamento do status | Considera escopo, prazo, equipe e custos; riscos de qualidade se conectam ao plano de qualidade |
| **Plano de Gerenciamento da Qualidade** [qualidade.md](qualidade.md) | Objetivos de qualidade priorizados, critérios de aceitação das entregas, definição de pronto, métricas estáticas, dinâmicas e de processo, verificações e testes, tratamento de defeitos por severidade e matriz de conformidade requisito × caso de teste | Verifica os requisitos e se apoia na integração contínua e no fluxo de Pull Requests |
| **Relatório final** | Contexto, equipe, descrição do sistema, práticas de qualidade e de configuração, conclusão e link do repositório | Consolida o trabalho e conecta os artefatos ao sistema desenvolvido |

## 4. Visão geral do sistema

**Usuários**
- **Proprietário:** acessa a área administrativa autenticada por token, gerencia quadras e consulta agendamentos.
- **Cliente:** não precisa de cadastro nem de autenticação. O telefone o identifica para o limite diário de agendamentos.

**Funcionalidades**
- Cadastro, consulta, atualização e gerenciamento de quadras
- Gerenciamento da disponibilidade das quadras
- Consulta de horários ocupados
- Agendamentos sem necessidade de cadastro ou autenticação do cliente, com confirmação automática
- Limite de dois agendamentos ativos por dia para cada cliente, identificado pelo telefone
- Bloqueio de agendamentos conflitantes na mesma quadra e horário
- Cancelamento de agendamentos e liberação dos respectivos horários
- Autenticação de usuários por meio de tokens
- Consulta de agendamentos com filtros por data e período
- Integração com a API Open-Meteo para consulta da previsão do tempo

## 5. Tecnologias e arquitetura

| Camada | Tecnologia |
| :-- | :-- |
| Frontend | Flutter e Dart (aplicação web) |
| Backend | Python, Django e Django REST Framework (API REST) |
| Banco de dados | SQLite no ambiente de desenvolvimento, com suporte a PostgreSQL |
| Comunicação | Requisições HTTP com troca de dados em JSON |
| Integração contínua | GitHub Actions |
| Versionamento | Git e GitHub |

A aplicação foi estruturada com separação entre as camadas de apresentação, de processamento das regras de negócio e de persistência dos dados, o que facilita a manutenção, a integração e a evolução do sistema.

## 6. Desenvolvimento

### 6.1 Backend

Foi desenvolvida uma API REST responsável por processar as solicitações, gerenciar as informações e aplicar as regras de negócio. Ela implementa as funcionalidades listadas na seção 4, incluindo a integração com a Open-Meteo. Para a persistência, utilizou-se SQLite no desenvolvimento, com suporte a PostgreSQL.

### 6.2 Frontend

A interface web foi desenvolvida em Flutter, buscando uma experiência simples e intuitiva. Foram implementadas telas para visualização das quadras, seleção de datas e horários, preenchimento dos dados do cliente e confirmação dos agendamentos. A interface mostra os horários ocupados, as mensagens de confirmação e os erros retornados pelo backend, para que o usuário saiba o resultado de cada ação.

### 6.3 Integração entre frontend e backend

A comunicação ocorre por requisições HTTP em JSON. No frontend, serviços específicos centralizam o acesso à API, permitindo consultar as quadras cadastradas, identificar os horários ocupados e realizar agendamentos com persistência no banco. A integração foi incorporada à branch `develop` por meio de Pull Requests, consolidando o trabalho dos integrantes.

## 7. Gerenciamento da qualidade

### 7.1 Padronização e organização do código

A estrutura separa as responsabilidades dos componentes. No backend, há modelos, serializers, views, rotas e serviços. No frontend, há modelos de dados, serviços de comunicação com a API e configurações de conexão. Essa organização reduz o acoplamento, facilita a identificação e a correção de problemas e favorece a manutenção e a inclusão de novas funcionalidades.

### 7.2 Validação das regras de negócio

Foram implementados mecanismos no backend para garantir a consistência dos dados e o cumprimento dos requisitos:

- Validação dos campos obrigatórios dos agendamentos
- Validação e padronização dos números de telefone
- Bloqueio de reservas em datas anteriores à data atual
- Bloqueio de agendamentos em quadras inativas
- Controle do limite diário de agendamentos por cliente
- Prevenção de conflitos de horários
- Controle de autenticação para operações administrativas
- Tratamento de requisições inválidas e de falhas de comunicação com serviços externos

Também foram implementadas restrições de integridade e mecanismos transacionais no banco de dados, reduzindo o risco de registros duplicados e inconsistências durante os agendamentos.

### 7.3 Integração contínua

Foram configurados dois fluxos com GitHub Actions: `backend-ci.yml` e `flutter-ci.yml`. Separá-los permite aplicar verificações específicas a cada tecnologia e facilita identificar a origem dos problemas. Ambos rodam em ambiente Ubuntu e têm controle de concorrência, que cancela execuções anteriores do mesmo grupo quando uma nova começa.

| Fluxo | Gatilhos | Verificações |
| :-- | :-- | :-- |
| Backend | Pull Request para `develop` ou `main`; execução manual | Instalação de dependências, verificação da configuração do Django, identificação e aplicação de migrações pendentes, testes automatizados |
| Frontend | Qualquer Pull Request; push para `develop` ou `main`; execução manual | Instalação de dependências, formatação do código Dart, análise estática (`flutter analyze`), testes (`flutter test`), compilação Web em modo release |

Essas verificações permitem identificar cedo falhas de configuração, problemas de formatação, inconsistências nas migrações e erros nos testes, contribuindo para a prevenção de defeitos e reduzindo a dependência de conferências manuais.

## 8. Gerenciamento da configuração

### 8.1 Controle de versão e organização do repositório

O arquivo `.gitignore` exclui arquivos temporários, dependências instaladas, ambientes virtuais, configurações locais e artefatos gerados na execução e na compilação. Arquivos de variáveis de ambiente, como `.env`, também são excluídos, exceto o `.env.example`, que oferece um modelo de configuração sem expor dados de cada integrante. Isso mantém o repositório organizado e previne o compartilhamento acidental de informações sensíveis.

### 8.2 Estratégia de branches e Pull Requests

| Branch | Finalidade |
| :-- | :-- |
| `main` | Versão consolidada do sistema |
| `develop` | Integração das funcionalidades desenvolvidas |
| Branches específicas | Funcionalidades, correções e atividades individuais |

As alterações são integradas por Pull Requests, o que permite acompanhar as modificações, identificar conflitos e executar a integração contínua antes de incorporar o código. A estratégia permitiu trabalho paralelo, com menos interferência entre atividades e mais rastreabilidade.

## 9. Conclusão

A realização deste trabalho nos permitiu aplicar, num projeto concreto, o que a disciplina apresenta sobre gerência de projetos de software. Partimos do contexto proposto, definimos premissas e transformamos o escopo em uma sequência de artefatos: visão, requisitos, EAP, cronograma, custos, riscos e qualidade. Perceber como cada documento depende dos outros foi um dos principais aprendizados. Uma estimativa de custo só faz sentido se estiver ligada às atividades do cronograma, e o cronograma só é confiável se cobrir o escopo da EAP. Os riscos e as métricas de qualidade, por sua vez, precisam considerar prazo, equipe e orçamento. Também vimos que o planejamento é iterativo: os artefatos foram sendo detalhados e ajustados à medida que o projeto avançava.

Do ponto de vista técnico, o grupo consolidou a separação de responsabilidades entre frontend e backend, a comunicação entre eles por uma API REST e o uso de branches e Pull Requests para trabalhar em paralelo sem comprometer a versão principal. A integração contínua com GitHub Actions deu um controle de qualidade automático e mostrou o valor de verificar formatação, análise estática, migrações e testes antes de integrar o código. Os cuidados com a configuração do repositório, como o `.gitignore` e o `.env.example`, reforçaram a importância de proteger informações sensíveis e de facilitar o trabalho colaborativo.

Na dimensão humana, a divisão clara de papéis, a comunicação constante e a distribuição das tarefas conforme a disponibilidade de cada integrante foram essenciais para cumprir o prazo. A experiência mostrou que acompanhar o progresso com frequência, registrar decisões e dividir o conhecimento técnico reduz retrabalho e riscos.

## 10. Repositório

https://github.com/Vivian-Duarte/Set-Point-Arena
