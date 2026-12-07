# Relatório Final

## Set Point Arena - Sistema Web para Agendamento de Quadras de Tênis

**Integrantes do grupo:**

- Christiane Barros Giestas Soares
- Ivyna Alves Santos Magalhães
- Milton Paulo de Magalhães Júnior
- Nicholas Arthur Guimarães Andrade
- Vívian Evelyn Duarte

**Repositório no GitHub:** [Set Point Arena](https://github.com/Vivian-Duarte/Set-Point-Arena)

## 1. Introdução

Este trabalho propõe o Set Point Arena, um sistema web para agendamento de quadras de tênis. O sistema atende dois perfis: o cliente, que consulta quadras e horários e agenda ou cancela uma reserva de 1 hora sem precisar de conta ou login, informando nome completo e telefone; e o proprietário do espaço, que faz login, cadastra e gerencia as quadras, as disponibiliza para agendamento e consulta as locações realizadas por data e período.

### Objetivo do trabalho

Aplicar conceitos de gerência de projetos de software, com base no Guia PMBOK, para definir, organizar, estimar e acompanhar o desenvolvimento do sistema, produzindo os artefatos de planejamento exigidos e construindo a aplicação web em Flutter. O planejamento foi tratado como um processo iterativo: os documentos foram detalhados e refinados conforme o grupo obteve mais informações ao longo do desenvolvimento.

### Premissas adotadas

As principais premissas, declaradas nos artefatos, foram:

- Equipe de 5 integrantes, com disponibilidade de 4 horas diárias cada (20 horas-pessoa por dia).
- Custo econômico de R$ 15,00 por hora de trabalho e reserva de contingência de 10%.
- Banco de dados e hospedagem em planos gratuitos, sem custo financeiro real de infraestrutura.
- Cliente identificado pelo telefone para controle do limite de dois agendamentos por dia.
- Inclusão da consulta de previsão do tempo (API Open-Meteo) como funcionalidade complementar, coerente com o contexto do sistema.
- Desenvolvimento em ciclo ágil, com quatro Sprints, e prazo final em 06/12/2026.

## 2. Equipe e papéis

| Integrante | Papel | Principais responsabilidades |
| --- | --- | --- |
| Christiane Barros Giestas Soares | Desenvolvedora front-end | Construção da página inicial em Flutter;<br>Seção para cancelar agendamento;<br>Testes end-to-end em Cypress;<br>Redação e revisão do relatório final. |
| Nicholas Arthur Guimarães Andrade | Desenvolvedor front-end | Interfaces em Flutter;<br>Documento de gerenciamento de custos (premissas, estimativas e orçamento);<br>Relatório final. |
| Vívian Evelyn Duarte | Desenvolvedora de base, back-end e CI/CD | Estrutura inicial que sustentou o desenvolvimento do sistema;<br>Back-end;<br>Pipelines de integração contínua;<br>Plano de gerenciamento de riscos;<br>Relatório final. |
| Ivyna Alves Santos Magalhães | Desenvolvedora back-end | Back-end, incluindo funcionalidade adicional da API;<br>Documento de visão;<br>Organização e consolidação final da documentação;<br>Relatório final. |
| Milton Paulo de Magalhães Júnior | Desenvolvedor back-end | Back-end;<br>Documento de gerenciamento do tempo (Sprints, dependências e marcos);<br>Relatório final. |

## 3. Artefatos

Os artefatos foram elaborados de forma integrada: o escopo definido na visão e nos requisitos orienta a EAP, a EAP sustenta o cronograma e a planilha de custos, e esses três servem de base para os planos de riscos e de qualidade.

| Artefato | O que contém | Como se integra aos demais |
| --- | --- | --- |
| **Documento de Visão** | Propósito do sistema, oportunidade de negócio, declaração do problema, usuários, premissas e restrições, histórias de usuário (como/quero/para) com cenários de teste em DADO/QUANDO/ENTÃO e requisitos não funcionais | Origem do escopo; as histórias e requisitos alimentam a EAP, o cronograma e a matriz de testes |
| **Documento de Requisitos** | Requisitos funcionais (consulta e gestão de quadras, agendamento com regras, cancelamento, autenticação, consulta por data e período) e não funcionais (usabilidade, desempenho, segurança, disponibilidade, carga, confiabilidade, manutenção e plataforma) | Requisitos rastreados pelos casos de teste do plano de qualidade |
| **Estrutura Analítica do Projeto (EAP)** | Decomposição do trabalho em entregas e pacotes de trabalho: gerenciamento do projeto, back-end, front-end, qualidade e testes, implantação e entrega | Define o escopo que o cronograma e os custos precisam cobrir |
| **Cronograma** | Quatro Sprints entre 12/10/2026 e 03/12/2026, atividades, durações, dependências Término-Início, antecipações e esperas, caminho crítico, marcos, responsáveis e controle de mudanças, modelado no GanttProject | Cada atividade corresponde a pacotes da EAP e fornece as horas usadas nos custos |
| **Planilha de Custos** | Premissas, mão de obra por atividade (R$ 15,00/hora), complementos de escopo, demais custos (ferramentas e infraestrutura gratuitas), contingência de 10% e orçamento estimado de R$ 7.326,00 sobre 444 horas-pessoa | Construída sobre o cronograma; a contingência cobre custos dos riscos |
| **Plano de Gerenciamento de Riscos** | 15 riscos com área, classificação, probabilidade, impacto, grau, mitigação e contingência, e acompanhamento do status | Considera escopo, prazo, equipe e custos; riscos de qualidade se conectam ao plano de qualidade |
| **Plano de Gerenciamento da Qualidade** | Objetivos de qualidade priorizados, critérios de aceitação das entregas, definição de pronto, métricas estáticas, dinâmicas e de processo, verificações e testes, tratamento de defeitos por severidade e matriz de conformidade requisito × caso de teste | Verifica os requisitos e se apoia na integração contínua e no fluxo de Pull Requests |

## 4. Visão Geral do Sistema

O grupo desenvolveu uma aplicação web para agendamento de quadras de tênis, utilizando Flutter e Dart no frontend, Python, Django e Django REST Framework no backend. A aplicação foi estruturada com a separação entre as camadas de apresentação, processamento das regras de negócio e persistência dos dados, facilitando a integração, a manutenção e a evolução do sistema.

### 4.1. Desenvolvimento do Backend

Foi desenvolvida uma API REST responsável pelo processamento das solicitações, gerenciamento das informações e aplicação das regras de negócio do sistema. Entre as funcionalidades implementadas, destacam-se:

- Cadastro, consulta, atualização e gerenciamento de quadras;
- Gerenciamento da disponibilidade das quadras;
- Consulta de horários ocupados;
- Realização de agendamentos sem necessidade de cadastro ou autenticação do cliente;
- Confirmação automática dos agendamentos;
- Limitação de dois agendamentos ativos por dia para cada cliente, identificado pelo número de telefone;
- Bloqueio de agendamentos conflitantes na mesma quadra e horário;
- Cancelamento de agendamentos e liberação dos respectivos horários;
- Autenticação de usuários por meio de tokens;
- Consulta de agendamentos com filtros por data e período;
- Integração com a API Open-Meteo para consulta da previsão do tempo.

Para a persistência dos dados, foi utilizado o banco de dados SQLite no ambiente de desenvolvimento, com suporte ao PostgreSQL.

### 4.2. Desenvolvimento do Frontend

Foram implementadas interfaces para visualização das quadras, seleção de datas e horários, preenchimento dos dados do cliente e confirmação dos agendamentos. A aplicação também apresenta informações sobre horários ocupados, mensagens de confirmação e tratamento de erros retornados pelo backend, permitindo que o usuário acompanhe o resultado de suas ações.

### 4.3. Integração entre Frontend e Backend

A comunicação entre o frontend e o backend foi realizada por meio de requisições HTTP, utilizando o formato JSON para a troca de informações. Foram desenvolvidos serviços específicos no frontend para centralizar a comunicação com a API, possibilitando a consulta das quadras cadastradas, a identificação dos horários ocupados e a realização de agendamentos com persistência das informações no banco de dados. A integração foi incorporada à branch `develop` por meio de Pull Requests, consolidando as funcionalidades desenvolvidas pelos integrantes do grupo.

### 4.4. Gerenciamento da Configuração

Para organizar o desenvolvimento colaborativo, foi adotada uma estratégia de controle de versão baseada na utilização de branches no GitHub, estruturadas da seguinte forma:

- **`main`:** destinada à versão consolidada do sistema;
- **`develop`:** destinada à integração das funcionalidades desenvolvidas;
- **Branches específicas:** destinadas ao desenvolvimento de funcionalidades, correções e atividades individuais.

A integração das alterações foi realizada por meio de Pull Requests, possibilitando o acompanhamento das modificações, a identificação de conflitos e a execução das verificações de integração contínua antes da incorporação do código. Essa estratégia permitiu que os integrantes trabalhassem paralelamente, reduzindo o risco de interferência entre as atividades e proporcionando maior rastreabilidade das alterações realizadas.

### 4.5. Gerenciamento da Qualidade

Como atividade de gerenciamento da qualidade, foi adotada uma estrutura de código baseada na separação de responsabilidades entre os componentes da aplicação. No backend, foram utilizadas estruturas específicas para modelos, serializers, views, rotas e serviços. No frontend, foram organizados modelos de dados, serviços de comunicação com a API e configurações de conexão.

Essa organização contribui para a redução do acoplamento entre os componentes, facilita a identificação e a correção de problemas e favorece a manutenção e a implementação de novas funcionalidades.

### 4.6. Controle da Qualidade

Como atividade de controle da qualidade do código-fonte, foram configurados dois fluxos de integração contínua utilizando GitHub Actions:

- **`backend-ci.yml`:** responsável pelas verificações do backend;
- **`flutter-ci.yml`:** responsável pelas verificações do frontend.

A separação dos fluxos permite realizar verificações específicas para cada tecnologia e facilita a identificação da origem dos problemas. Ambos utilizam ambientes Ubuntu e mecanismos de controle de concorrência, responsáveis por cancelar execuções anteriores do mesmo grupo quando uma nova execução é iniciada.

**Gatilhos de execução:**

- **Backend:** executado em Pull Requests direcionados às branches `develop` ou `main`, além da possibilidade de execução manual;
- **Frontend:** executado em Pull Requests, em operações de push nas branches `develop` ou `main` e por acionamento manual.

**Verificações realizadas no backend:**

- Instalação das dependências;
- Verificação da configuração do Django;
- Identificação e aplicação de migrações pendentes;
- Execução de testes automatizados.

**Verificações realizadas no frontend:**

- Instalação das dependências;
- Formatação do código Dart;
- Análise estática do código (`flutter analyze`);
- Execução de testes automatizados (`flutter test`);
- Compilação da aplicação web em modo release.

Essas verificações permitem identificar antecipadamente falhas de configuração, problemas de formatação, inconsistências nas migrações e erros nos testes, contribuindo para a prevenção de defeitos, a padronização das verificações e a redução da dependência de conferências manuais.

Foram implementados mecanismos de validação no backend para garantir a consistência das informações e o cumprimento das regras de negócio estabelecidas nos requisitos do projeto.

As principais medidas adotadas foram:

- Validação dos campos obrigatórios dos agendamentos;
- Validação e padronização dos números de telefone;
- Bloqueio de agendamentos em datas anteriores à data atual;
- Bloqueio de agendamentos em quadras inativas;
- Controle do limite diário de agendamentos por cliente;
- Prevenção de conflitos de horários;
- Controle de autenticação para operações administrativas;
- Tratamento de requisições inválidas e falhas de comunicação com serviços externos.

Também foram implementadas restrições de integridade e mecanismos transacionais no banco de dados, reduzindo o risco de registros duplicados e inconsistências durante a realização dos agendamentos.

## Conclusão

A realização deste trabalho permitiu ao grupo aplicar, em um projeto concreto, os conhecimentos adquiridos na disciplina de Gerência de Projetos de Software. A partir do contexto proposto e da definição das premissas, foram elaborados os artefatos de planejamento relacionados à visão, aos requisitos, à EAP, ao cronograma, aos custos, aos riscos e à qualidade.

Um dos principais aprendizados foi compreender a interdependência entre esses artefatos. As estimativas de custos devem estar relacionadas às atividades do cronograma, que, por sua vez, deve contemplar o escopo definido na EAP. Os riscos e as métricas de qualidade também precisam considerar os prazos, a equipe e o orçamento disponíveis. Além disso, o desenvolvimento do trabalho evidenciou o caráter iterativo do planejamento, uma vez que os artefatos foram detalhados e ajustados ao longo do projeto.

No aspecto técnico, o grupo pôde ampliar seus conhecimentos sobre a separação de responsabilidades entre frontend e backend, a comunicação por meio de uma API REST e a utilização de branches e Pull Requests para o desenvolvimento colaborativo. A integração contínua com GitHub Actions demonstrou a importância da automatização das verificações de formatação, análise estática, migrações e testes antes da integração do código. A organização do repositório também reforçou a importância da proteção de informações sensíveis e da padronização do ambiente de desenvolvimento.

No aspecto colaborativo, a definição clara de papéis, a comunicação constante e a distribuição das tarefas conforme a disponibilidade dos integrantes foram essenciais para o cumprimento do prazo. A experiência demonstrou que o acompanhamento frequente do progresso, o registro das decisões e o compartilhamento do conhecimento técnico contribuem para a redução de riscos e retrabalhos.
