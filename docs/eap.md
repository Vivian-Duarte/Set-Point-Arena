# Estrutura Analítica do Projeto (EAP)

A EAP decompõe o trabalho necessário para entregar o sistema em **entregas** e **pacotes de trabalho**, no nível de detalhe usado pelo cronograma e pela planilha de custos. A soma das horas planejadas é de **444 horas-pessoa** (270 h das atividades do cronograma e 174 h dos complementos).

## 1. Visão hierárquica

```
Set Point Arena
├── 1. Gerenciamento do projeto
│   ├── 1.1 Documento de Visão
│   ├── 1.2 Documento de Requisitos
│   ├── 1.3 Planejamento
│   │   ├── 1.3.1 EAP
│   │   ├── 1.3.2 Cronograma (GanttProject)
│   │   ├── 1.3.3 Planilha de custos
│   │   ├── 1.3.4 Plano de riscos
│   │   └── 1.3.5 Plano da qualidade
│   ├── 1.4 Monitoramento e controle
│   └── 1.5 Encerramento (relatório final, PDF e .zip)
├── 2. Backend (Django + Django REST Framework)
│   ├── 2.1 Infraestrutura: banco de dados e API
│   ├── 2.2 Quadras: cadastro, atualização e gestão
│   ├── 2.3 Disponibilidade das quadras
│   ├── 2.4 Agendamento e regras de negócio
│   ├── 2.5 Cancelamento de agendamentos
│   ├── 2.6 Autenticação por token (proprietário)
│   ├── 2.7 Consulta de agendamentos e relatórios por período
│   ├── 2.8 Integração com Open-Meteo
│   ├── 2.9 Recuperação de senha (planejado)
│   └── 2.10 Pagamento, cronômetro e comprovante (planejado)
├── 3. Frontend (Flutter Web)
│   ├── 3.1 Prototipação e revisão de UI/UX
│   ├── 3.2 Telas do cliente
│   ├── 3.3 Painel do proprietário
│   └── 3.4 Serviços de acesso à API
├── 4. Qualidade e testes
│   ├── 4.1 Integração contínua (backend e Flutter)
│   ├── 4.2 Inspeções e revisões de código
│   ├── 4.3 Testes funcionais, de integração, segurança e correções
│   └── 4.4 Testes de carga (80 usuários / 2 s)
└── 5. Implantação e entrega
    ├── 5.1 Repositório, branches e configuração
    ├── 5.2 Publicação web e backup
    └── 5.3 Apresentação do sistema
```

## 2. Dicionário da EAP

| Código | Pacote de trabalho | Entrega / critério de conclusão | Origem no cronograma e custos | Responsável |
| :-- | :-- | :-- | :-- | :-- |
| 1.1 | Documento de Visão | Documento v1.2 aprovado pela equipe | X06 | Ivyna |
| 1.2 | Documento de Requisitos | Requisitos funcionais e não funcionais claros e verificáveis | X06 | Equipe |
| 1.3.1 | EAP | Entregas e pacotes alinhados ao escopo | X06 | Equipe |
| 1.3.2 | Cronograma | Sprints, dependências, durações, marcos e responsáveis | X07 | Milton |
| 1.3.3 | Planilha de custos | Mão de obra, demais custos, contingência e orçamento | X07 | Nicholas |
| 1.3.4 | Plano de riscos | Riscos com probabilidade, impacto e respostas | X07 | Vívian |
| 1.3.5 | Plano da qualidade | Critérios, métricas, testes e matriz de conformidade | X07 | Christiane |
| 1.4 | Monitoramento e controle | Acompanhamento semanal, retrospectivas por Sprint e controle de mudanças | Todo o cronograma | Equipe |
| 1.5 | Encerramento | Relatório final, PDF consolidado e .zip entregues até 06/12/2026 | X11 | Equipe |
| 2.1 | Infraestrutura: banco de dados e API | Banco e API em funcionamento (Sprint 1) | Infra (16 h) | Vívian |
| 2.2 | Quadras: cadastro, atualização e gestão | CRUD de quadras funcionando via API | HU5 e X04 | Backend |
| 2.3 | Disponibilidade das quadras | Quadra ativa ou inativa; inativa não aceita reserva | X04 | Backend |
| 2.4 | Agendamento e regras de negócio | Reserva de 1 h com nome e telefone, confirmação automática, limite de 2 por dia por telefone, bloqueio de conflito, horários ocupados | HU2, X02 e X03 | Backend |
| 2.5 | Cancelamento de agendamentos | Cancelamento com liberação do horário | HU4 | Backend |
| 2.6 | Autenticação por token | Login do proprietário e proteção das rotas administrativas | X01 | Backend |
| 2.7 | Consulta de agendamentos e relatórios | Consulta com filtros por data e período, com identificação dos clientes | HU3 e X05 | Backend |
| 2.8 | Integração com Open-Meteo | Previsão do tempo consumida pela API, com tratamento de falhas | Funcionalidade complementar (premissa) | Ivyna |
| 2.9 | Recuperação de senha | Planejado na Sprint 2 (30 h) | HU1 | Backend |
| 2.10 | Pagamento, cronômetro e comprovante | Planejado na Sprint 3 (80 h) | HU6 | Backend |
| 3.1 | Prototipação e revisão de UI/UX | Fluxos e telas revisados | X08 | Frontend |
| 3.2 | Telas do cliente | Visualização de quadras, seleção de data e horário, formulário e confirmação | HU2, HU4 e X02 | Christiane, Nicholas |
| 3.3 | Painel do proprietário | Login, gestão de quadras e consulta de agendamentos | HU3, HU5 e X01 | Christiane, Nicholas |
| 3.4 | Serviços de acesso à API | Camada que centraliza as chamadas HTTP em JSON | Todas as HUs | Christiane, Nicholas |
| 4.1 | Integração contínua | `backend-ci.yml` e `flutter-ci.yml` executando nos Pull Requests | X09 e X10 | Vívian |
| 4.2 | Inspeções e revisões de código | Todo PR revisado por outro integrante | X09 | Equipe |
| 4.3 | Testes funcionais, de integração, segurança e correções | Matriz de conformidade executada, sem defeito crítico aberto | X09 (24 h) | Equipe |
| 4.4 | Testes de carga | 80 usuários simultâneos com resposta ≤ 2 s | Testes de carga (12 h) | Equipe |
| 5.1 | Repositório, branches e configuração | `main`, `develop`, branches por tarefa, `.gitignore` e `.env.example` | X10 | Vívian |
| 5.2 | Publicação web e backup | Sistema acessível pelo navegador; backup e documentação de configuração | X10 | Backend |
| 5.3 | Apresentação do sistema | Demonstração das funcionalidades e das lições aprendidas | X11 (8 h) | Equipe |

📝 *Onde consta "Backend", "Frontend" ou "Equipe", a divisão por pessoa é detalhada com base no histórico do GitHub.*

## 3. Cobertura e rastreabilidade

- **Requisitos → EAP:** cada requisito funcional (RF02 a RF11) corresponde a pacotes dos grupos 2 e 3; os requisitos não funcionais são cobertos pelos grupos 4 e 5 (desempenho e carga em 4.4, segurança em 2.6 e 4.3, usabilidade em 3.1, backup em 5.2, plataforma em 3.2 e 3.3).
- **EAP → cronograma e custos:** todos os pacotes têm origem em atividades do cronograma ou nos complementos (X01 a X11), exceto 2.8, que foi incluído como funcionalidade complementar declarada nas premissas.
- **Riscos e qualidade:** os pacotes 4.1 a 4.4 materializam as respostas dos planos de riscos e de qualidade.
