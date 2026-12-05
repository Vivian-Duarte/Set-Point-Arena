# Gerenciamento de Tempo

## 1. Abordagem

O prazo é fixo e inegociável: **06/12/2026**. A equipe adotou ciclo de vida ágil em **quatro Sprints**, entregando as Histórias de Usuário e os requisitos obrigatórios. O cronograma é modelado no **GanttProject** e o avanço técnico é acompanhado pelo **GitHub** (commits e Pull Requests).

As Sprints mitigam os riscos de atraso por estimativa incorreta (R05) e de indisponibilidade da equipe (R09), pois cada iteração é validada ao final.

## 2. Estimativas e recursos

- Esforço medido em horas-pessoa. Equipe de 5 desenvolvedores, 4 h/dia cada: **20 h-pessoa por dia**.
- Custo padrão de R$ 15,00/hora. Mão de obra: **R$ 6.660,00** (atividades + complementos) e **R$ 7.326,00** com 10% de contingência.
- Principal incerteza: curva de aprendizado de Flutter e do backend Django/DRF (riscos R03 e R10), tratada com reservas de tempo nas tarefas críticas.

## 3. Atividades e durações

| Sprint | Atividade | Início | Duração (dias úteis) | Horas |
| :-- | :-- | :-- | :--: | :--: |
| 1 | Infra: banco de dados e API | 19/11/2026 | 4 | 16 |
| 1 | HU5: Cadastro de quadras | 30/11/2026 | 6 | 36 |
| 2 | HU2: Consulta de quadras | 30/11/2026 | 5 | 40 |
| 2 | HU1: Recuperação de senha | 30/11/2026 | 5 | 30 |
| 3 | HU6: Integração de pagamento | 30/11/2026 | 5 | 40 |
| 4 | HU4: Cancelamento de agendamento | 30/11/2026 | 4 | 32 |
| 4 | HU3: Histórico de agendamentos | 30/11/2026 | 3 | 24 |
| 4 | Testes de carga (80 usuários / 2 s) | 30/11/2026 | 3 | 12 |

Complementos de escopo (174 h): login do proprietário (X01), reserva com regras (X02), consulta de horários (X03), gestão de quadras (X04), relatórios por período (X05), documentos (X06 e X07), UI/UX (X08), testes e correções (X09), implantação e backup (X10), apresentação (X11).

**Total: 270 h + 174 h = 444 h-pessoa.**

## 4. Dependências lógicas

- Relações Término-Início. Infraestrutura (banco e API) precede o Cadastro de Quadras.
- Pagamento exige antes as regras de limite de horários e a Consulta de Quadras.
- **Antecipação (Lead):** o frontend começa com dados mockados antes de a API estar completa.
- **Espera (Lag):** intervalo entre o fim do código e os testes de carga, para estabilizar o banco gratuito antes do estresse.

## 5. Marcos e caminho crítico

| Marco | Data |
| :-- | :-- |
| Início do projeto | 12/10/2026 |
| Fim das atividades de desenvolvimento | 27/11/2026 |
| Entrega interna | 03/12/2026 |
| Prazo final da disciplina | 06/12/2026 |

Caminho crítico: infraestrutura e cadastro → consulta de quadras e autenticação → regras de limite diário e pagamento → testes de carga. Atrasos nessa sequência consomem a margem de 03/12 a 06/12.

## 6. Monitoramento e controle de mudanças

O progresso é comparado ao cronograma base pelos commits e Pull Requests do GitHub. Como o prazo não pode ser estendido, mudanças e escopo tardio (como relatórios por período) são absorvidos por **fast-tracking** (frontend e backend em paralelo, aceitando mais risco técnico) e por redistribuição de esforço entre os integrantes com mais disponibilidade.

## 7. Situação real × planejado

| Item | Planejado | Real |
| :-- | :-- | :-- |
| Término do desenvolvimento | 27/11/2026 | 05/12/2026 |
| Entrega interna | 03/12/2026 | 06/12/2026 |
| Atividades não concluídas ou removidas | — | 📝 |
