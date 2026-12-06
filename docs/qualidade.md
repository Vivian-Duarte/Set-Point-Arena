# Plano de Gerenciamento da Qualidade

## 1. Introdução e premissas

Este plano define como a qualidade é planejada, garantida e controlada, tanto no **produto** quanto no **processo** de gerenciamento e desenvolvimento. Segundo o Guia PMBOK, ele cobre os três processos de qualidade: *planejar o gerenciamento da qualidade*, *gerenciar a qualidade* e *controlar a qualidade*.

**Premissas**
- Equipe de 5 integrantes, com papéis rotativos de revisão.
- Desenvolvimento iterativo em ciclos curtos (Sprints), com revisão ao final de cada ciclo.
- Código versionado no GitHub; alterações integradas por Pull Requests (branches `main`, `develop` e branches por tarefa).
- Frontend em Flutter/Dart; backend em Python, Django e Django REST Framework; persistência em SQLite no desenvolvimento, com suporte a PostgreSQL.
- O cliente final não possui conta: apenas nome completo e telefone são coletados no agendamento.
- Autenticação (por token) apenas para o proprietário do espaço.
- A turma e o professor atuam como partes interessadas e validam o sistema na apresentação.

## 2. Objetivos de qualidade

Como não é possível otimizar todos os atributos ao mesmo tempo, priorizamos o que mais importa para o contexto do sistema.

| Atributo | Prioridade | Importância |
| :-- | :-- | :-- |
| Confiabilidade | Alta | Sem agendamento duplo e sem violar o limite de 2 horários por dia |
| Usabilidade | Alta | O cliente não tem login, então o agendamento deve ser simples |
| Segurança | Alta | Área do proprietário protegida e dados pessoais tratados com cuidado |
| Desempenho | Média | Consulta de horários com resposta rápida |
| Manutenibilidade | Média | Código legível e modular, com camadas separadas |
| Portabilidade | Média | Funcionar nos principais navegadores, celulares e desktop |

## 3. Critérios de aceitação das entregas

| Entrega | Critério de aceitação | Verificação |
| :-- | :-- | :-- |
| Documentos de visão e requisitos | Requisitos claros, não ambíguos, verificáveis e ligados a uma necessidade da visão | Inspeção com checklist pela equipe |
| EAP, cronograma, custos | Coerentes entre si e com os requisitos; todos os pacotes de trabalho com responsável | Revisão cruzada de consistência |
| Planos de riscos e qualidade | Riscos com probabilidade, impacto e resposta; metas de qualidade mensuráveis | Revisão pelo gerente de projeto |
| Funcionalidade do sistema | Definição de pronto atendida | Revisão de ciclo |
| Sistema final | Fluxos de cliente e proprietário rodam sem defeito crítico; matriz de conformidade 100% executada | Testes de aceitação |
| PDF e repositório | Todos os artefatos, introdução, conclusão e link do GitHub presentes | Conferência final pelo responsável pela qualidade |

**Definição de pronto de uma funcionalidade:** implementada conforme o requisito; código aprovado por outro integrante; testes escritos e passando com o CI verde; análise estática sem avisos; sem defeitos críticos ou altos abertos; documentação afetada atualizada.

## 4. Métricas de qualidade do sistema e do processo

Usamos métricas dinâmicas, estáticas, de processo e de projeto. Componentes com medições anômalas são priorizados nas revisões.

| Métrica | Tipo | Meta | Como medir | Resultado |
| :-- | :-- | :-- | :-- | :-- |
| Tempo de resposta na consulta de horários | Dinâmica | ≤ 2 s | DevTools a cada ciclo; teste de carga com 80 usuários simultâneos | 📝 |
| Defeitos críticos abertos | Dinâmica | 0 na entrega final | GitHub Issues | 📝 |
| Cobertura de testes | Dinâmica | ≥ 70% geral; ≥ 90% nas regras de agendamento | `flutter test --coverage` (frontend); relatório de cobertura dos testes do Django (backend) | 📝 |
| Complexidade ciclomática por método | Estática | ≤ 10 | Análise estática a cada PR | 📝 |
| Avisos do analisador | Estática | 0 | `flutter analyze` (frontend), executado no CI | 📝 |
| Formatação do código | Estática | 100% conforme | Verificação de formatação Dart no CI | 📝 |
| PRs com revisão antes do merge | Processo | 100% | Histórico do GitHub | 📝 |
| Requisitos com caso de teste | Processo | 100% | Matriz de conformidade (seção 7) | 📝 |
| Índices de desempenho de prazo e custo (IDP e IDC) | Projeto | ≥ 0,9 | Cronograma e planilha de custos | 📝 |
| Disponibilidade do sistema | Dinâmica | ≥ 99% no horário comercial e nos picos | Monitoramento de disponibilidade | 📝 |

## 5. Procedimentos de verificação e testes

**Padrões adotados:** estilo oficial do Dart com `flutter_lints`; separação de responsabilidades (modelos, serializers, views, rotas e serviços no backend; modelos, serviços de API e configuração no frontend); ramos curtos por tarefa e integração via PR com ao menos 1 aprovação; mensagens de commit padronizadas; modelos de issue para defeitos e solicitações de mudança.

**Revisões e inspeções**
- Inspeção de requisitos antes de iniciar o desenvolvimento (equipe toda).
- Revisão de código em todo PR por outro integrante, usando o checklist abaixo.
- Revisão de ciclo ao final de cada Sprint, com retrospectiva para ajustar processo e padrões.

**Checklist de inspeção de código**
1. Variáveis inicializadas, *null safety* tratado e entradas inválidas (nome vazio, telefone inválido, data passada) validadas?
2. Todo laço termina, todos os casos de um `switch` são considerados e `async/await` é usado corretamente?
3. Erros de rede, de banco ou de serviços externos tratados e comunicados ao usuário?
4. Regras de negócio corretas: sem reserva dupla do mesmo horário e quadra, máximo de 2 horários por dia por cliente, duração fixa de 1 hora, quadra inativa não aceita reserva, horário liberado ao cancelar?
5. Rotas do proprietário protegidas por token, senhas criptografadas e nenhuma credencial no repositório (`.env` fora do controle de versão)?
6. Migrações do banco criadas, consistentes e aplicáveis sem erro?

**Níveis de teste**

| Nível | O que verifica | Ferramenta |
| :-- | :-- | :-- |
| Unitário (backend) | Regras de negócio: limite diário, conflito de horário, quadra inativa, cancelamento e liberação | Testes automatizados do Django |
| Unitário e widget (frontend) | Telas, validação de formulários e serviços | `flutter_test` |
| Integração | Fluxo completo de cliente e proprietário, do frontend à API | `integration_test` e testes da API |
| Carga | 80 usuários simultâneos com resposta ≤ 2 s | Teste de carga |
| Aceitação e compatibilidade | Critérios dos requisitos, navegadores e tamanhos de tela | Roteiro manual, com 3 a 5 usuários para usabilidade |

**Integração contínua (GitHub Actions)**

| Fluxo | Gatilhos | Verificações |
| :-- | :-- | :-- |
| `backend-ci.yml` | Pull Request para `develop` ou `main`; execução manual | Dependências, verificação da configuração do Django, migrações pendentes e testes automatizados |
| `flutter-ci.yml` | Qualquer Pull Request; push para `develop` ou `main`; execução manual | Dependências, formatação Dart, `flutter analyze`, `flutter test` e build Web em modo release |

Ambos os fluxos rodam em Ubuntu com controle de concorrência (execuções anteriores do mesmo grupo são canceladas). PR com falha não é integrado.

## 6. Identificação e tratamento de defeitos

| Severidade | Descrição | Prazo alvo |
| :-- | :-- | :-- |
| Crítica | Impede o uso ou viola regra central (ex.: agendamento duplo) | Mesmo ciclo / imediato |
| Alta | Funcionalidade importante com falha e sem alternativa simples | Ciclo corrente |
| Média | Falha com alternativa viável | Próximo ciclo |
| Baixa | Problema estético ou de texto | Conforme disponibilidade |

**Fluxo:** registrar no GitHub Issues (com passos para reproduzir) → classificar → atribuir responsável → corrigir → revisar e retestar → fechar. Não conformidades de processo, como PR integrado sem revisão, são registradas e tratadas na retrospectiva; a reincidência gera ação corretiva.

## 7. Avaliação da conformidade com os requisitos

Os IDs seguem o Documento de Visão v1.2. O campo *Status* recebe o resultado da execução (Aprovado / Reprovado / Corrigido).

| Requisito | Caso(s) de teste | Status |
| :-- | :-- | :-- |
| RF02 Consultar quadras disponíveis | TC-04 (quadras listadas), TC-05 (nenhuma quadra disponível) | 📝 |
| RF03 Proprietário consulta agendamentos realizados, com filtro por data e período | TC-06 (data sem reserva), TC-07 (data passada em modo leitura), TC-30 (filtro por período) | 📝 |
| RF04 Cancelar agendamento | TC-08 (opção de cancelar), TC-09 (horário liberado), TC-10 (oferta de novo agendamento) | 📝 |
| RF05 Cadastrar novas quadras | TC-11 (cadastro), TC-12 (confirmação e novo cadastro), TC-13 (campos obrigatórios em branco) | 📝 |
| RF06 Agendar com confirmação automática | TC-14 (reserva confirmada), TC-15 (mensagem de erro para horário ocupado, limite diário ou quadra inativa) | 📝 |
| RF07 Login do proprietário (token) | TC-27 (credenciais válidas e inválidas; rota protegida sem token) | 📝 |
| RF08 Reservar horário de 1 h com nome e telefone | TC-28 (limite de 2 por dia por telefone), TC-29 (data passada e quadra inativa), TC-26 (concorrência no mesmo horário e quadra) | 📝 |
| RF09 Consultar horários ocupados | TC-14 (reflexo da reserva na lista de horários) | 📝 |
| RF10 Gerenciar disponibilidade das quadras | TC-29 (quadra inativa não aceita reserva) | 📝 |
| RF11 Previsão do tempo (Open-Meteo) | TC-31 (previsão exibida; falha do serviço externo tratada) | 📝 |
| RNF1 Intuitivo para novos usuários, sem treinamento | TC-17 (teste com 3 a 5 usuários) | 📝 |
| RNF2 Resposta ≤ 2 s nas telas e agendamentos | TC-18 | 📝 |
| RNF3 Senhas armazenadas com criptografia | TC-19 (inspeção do código e do banco) | 📝 |
| RNF4 Disponibilidade ≥ 99% no horário comercial e nos picos | TC-20 (monitoramento) | 📝 |
| RNF5 80 usuários simultâneos sem passar de 2 s | TC-21 (teste de carga) | 📝 |
| RNF6 Timestamp exato dos cancelamentos | TC-22 (registro de data e hora no cancelamento) | 📝 |
| RNF7 Backups diários automáticos com logs | TC-23 (restauração a partir do backup) | 📝 |
| RNF8 Manutenções de preferência de madrugada | TC-24 (conferência da janela de manutenção) | 📝 |
| RNF9 Navegadores web modernos | TC-25 (execução nos principais navegadores) | 📝 |

**Itens registrados no Documento de Visão como fora do escopo final** (HU1 – recuperação de senha, e HU6 original – pagamento, cronômetro de 10 minutos e comprovante): os casos TC-01 a TC-03 e TC-14 a TC-16 originais não se aplicam ao sistema entregue.

## 8. Integração com os outros planos e marcos

1. **EAP e cronograma:** inspeções, testes, CI e conferência final são pacotes de trabalho (EAP 4 e 5) com esforço estimado e folga no cronograma.
2. **Custos:** horas de revisão e teste e as ferramentas entram na planilha como custo de prevenção e avaliação, esperando-se menos retrabalho.
3. **Riscos:** riscos de qualidade (falha nas regras de agendamento, testes cortados por atraso, baixa usabilidade, migrações inconsistentes) constam no plano de riscos. Respostas incluem revisão cruzada de PR nas regras críticas, CI obrigatório e validações no backend.

| Marco | Verificação | Critério de saída |
| :-- | :-- | :-- |
| M1 Visão e requisitos | Inspeção de requisitos | Requisitos aprovados pela equipe |
| M2 Planos | Revisão de consistência entre planos | Escopo, prazo e custo alinhados |
| M3 Primeiro incremento | Revisão de ciclo e testes unitários | Definição de pronto atendida |
| M4 Sistema completo | Testes de integração e aceitação | Sem defeito crítico; matriz de conformidade 100% executada |
| M5 Pré-entrega (até 06/12/2026) | Conferência final | Metas da seção 4 verificadas; PDF e repositório conferidos |

**Critério de conclusão deste plano:** documentado, com critérios e métricas claros, verificáveis e alinhados aos requisitos do sistema.
