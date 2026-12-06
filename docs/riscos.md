# Gerenciamento de Riscos

**Versão 1.2** · Revisão para a stack final (Flutter + Django/DRF). (riscos que citavam Firebase foram atualizados)

## 1. Matriz de riscos

| ID | Área | Risco | Classe | Prob. | Impacto | Grau |
| :-- | :-- | :-- | :-- | :-: | :-: | :-: |
| R01 | Funcionalidades | Erros nas regras de agendamento (reserva duplicada, mais de 2 horários por cliente no dia) | Técnico | Alta | Alto | Alto |
| R02 | Funcionalidades | Dificuldade em funcionalidades obrigatórias (autenticação do proprietário, relatórios) | Escopo | Média | Alto | Alto |
| R03 | Backend | Falha na integração Flutter ↔ API Django REST, impedindo cadastro ou consulta de agendamentos | Técnico | Média | Alto | Alto |
| R04 | Backend | Autenticação ou permissões da API mal configuradas, permitindo acesso ou alteração indevida | Técnico | Média | Alto | Alto |
| R05 | Prazo | Atraso por estimativa incorreta do tempo | Cronograma | Alta | Alto | Alto |
| R06 | Prazo | Atraso em testes e correções | Cronograma | Média | Alto | Alto |
| R07 | Coordenação | Requisitos mal interpretados por falta de esclarecimento com o professor | Externo | Média | Médio | Médio |
| R08 | Coordenação | Falta de alinhamento sobre mudanças de escopo ou critérios de avaliação | Escopo | Média | Médio | Médio |
| R09 | Equipe | Indisponibilidade por provas, estágios e outras atividades | Equipe | Alta | Alto | Alto |
| R10 | Equipe | Dificuldade técnica com Flutter, Dart ou Django/DRF | Equipe | Média | Médio | Médio |
| R11 | Infraestrutura | Indisponibilidade do banco ou da hospedagem | Ferramentas | Baixa | Alto | Médio |
| R12 | Infraestrutura | Incompatibilidade entre versões de Flutter, Python, Django e bibliotecas | Ferramentas | Média | Médio | Médio |
| R13 | Integração externa | Falha ou indisponibilidade da API Open-Meteo | Ferramentas | Média | Baixo | Baixo |
| R14 | Configuração | Exposição de credenciais ou arquivos `.env` no repositório | Técnico | Baixa | Alto | Médio |
| R15 | Dados | Inconsistência de migrações do banco entre integrantes | Técnico | Média | Médio | Médio |

## 2. Respostas

| ID | Mitigação (prevenção) | Contingência (se ocorrer) |
| :-- | :-- | :-- |
| R01 | Validações de regras de negócio no backend, restrições de integridade e transações no banco, testes funcionais | Corrigir validações e ajustar agendamentos incorretos |
| R02 | Requisitos detalhados, protótipos e funcionalidades essenciais primeiro | Reorganizar tarefas e concentrar esforço nas obrigatórias |
| R03 | Testes de integração desde o início; serviços centralizados no frontend para a API | Revisar a integração, corrigir erros e restaurar a última versão funcional |
| R04 | Autenticação por token nas operações administrativas; variáveis sensíveis fora do código; validação com testes | Restringir acessos afetados, corrigir regras e verificar alterações indevidas |
| R05 | Cronograma realista, entregas em Sprints e acompanhamento semanal | Redistribuir atividades e priorizar as obrigatórias |
| R06 | Tempo reservado no cronograma para testes; CI em todo Pull Request | Priorizar erros críticos e adiar melhorias opcionais |
| R07 | Registrar dúvidas e decisões e buscar esclarecimento cedo | Revisar requisitos e artefatos afetados |
| R08 | Registrar premissas e acompanhar orientações oficiais | Analisar impacto e atualizar requisitos, EAP e cronograma |
| R09 | Distribuir tarefas conforme disponibilidade e acompanhar entregas | Redistribuir entre os membros disponíveis |
| R10 | Estudos iniciais, compartilhamento de conhecimento, tarefas simples antes das complexas | Transferir tarefas críticas a quem tem mais domínio |
| R11 | Monitorar serviços e manter backups de dados e código | Usar ambiente local de demonstração (SQLite) e restaurar o serviço |
| R12 | Padronizar versões e testar atualizações antes de aplicá-las; CI valida build e testes | Reverter atualizações problemáticas |
| R13 | Tratar falhas de serviços externos no backend | Exibir o agendamento sem a previsão do tempo |
| R14 | `.gitignore` para `.env` e `.env.example` sem dados reais | Trocar credenciais expostas e limpar o histórico se necessário |
| R15 | CI identifica e aplica migrações pendentes; integração via `develop` | Reaplicar migrações a partir da `develop` |
