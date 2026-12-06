# Gerenciamento de Custos

## 1. Premissas

| Parâmetro | Valor | Observação |
| :-- | :-- | :-- |
| Equipe | 5 desenvolvedores | Frontend, backend e testes |
| Jornada | 4 h/dia por pessoa | 20 h-pessoa/dia |
| Custo/hora (frontend, backend, testes) | R$ 15,00 | Custo econômico estimado |
| Contingência | 10% sobre o subtotal | Cobre custos dos riscos identificados |
| Infraestrutura | 2 meses (12/10 a 03/12/2026) | Planos gratuitos |
| Prazo da disciplina | 06/12/2026 | |

## 2. Mão de obra — atividades do cronograma

| Atividade | Flutter (h) | Backend (h) | Testes (h) | Total (h) | Custo |
| :-- | :--: | :--: | :--: | :--: | --: |
| Infra: banco de dados e API | 0 | 16 | 0 | 16 | R$ 240,00 |
| HU5: Cadastro de quadras | 24 | 12 | 0 | 36 | R$ 540,00 |
| HU2: Consulta de quadras | 20 | 20 | 0 | 40 | R$ 600,00 |
| HU1: Recuperação de senha | 10 | 20 | 0 | 30 | R$ 450,00 |
| HU6: Integração de pagamento | 20 | 20 | 0 | 40 | R$ 600,00 |
| HU6: Cronômetro de 10 min e comprovante | 20 | 20 | 0 | 40 | R$ 600,00 |
| HU4: Cancelamento | 16 | 16 | 0 | 32 | R$ 480,00 |
| HU3: Histórico de agendamentos | 12 | 12 | 0 | 24 | R$ 360,00 |
| Testes de carga (80 usuários / 2 s) | 0 | 0 | 12 | 12 | R$ 180,00 |
| **Subtotal** | **122** | **136** | **12** | **270** | **R$ 4.050,00** |

## 3. Mão de obra — complementos de escopo

| ID | Entrega | Horas | Custo |
| :-- | :-- | :--: | --: |
| X01 | Login e controle de acesso do proprietário | 16 | R$ 240,00 |
| X02 | Reserva efetiva (1 h, ≤ 2 por dia, nome e telefone) | 26 | R$ 390,00 |
| X03 | Consulta de horários disponíveis | 14 | R$ 210,00 |
| X04 | Gerenciamento e disponibilização de quadras | 14 | R$ 210,00 |
| X05 | Relatórios por período com identificação dos clientes | 16 | R$ 240,00 |
| X06 | Documento de visão, requisitos e EAP | 16 | R$ 240,00 |
| X07 | Cronograma, custos, riscos e plano da qualidade | 14 | R$ 210,00 |
| X08 | Prototipação e revisão de UI/UX | 10 | R$ 150,00 |
| X09 | Testes funcionais, integração, segurança e correções | 24 | R$ 360,00 |
| X10 | Implantação, backup, repositório e publicação web | 16 | R$ 240,00 |
| X11 | Conclusão e apresentação funcional | 8 | R$ 120,00 |
| | **Subtotal** | **174** | **R$ 2.610,00** |

## 4. Demais custos (atualizado para a stack final)

| Categoria | Item | Custo |
| :-- | :-- | --: |
| Licenças e ferramentas | Flutter / Dart SDK | R$ 0,00 |
| Licenças e ferramentas | Python, Django e Django REST Framework *(substitui Firebase)* | R$ 0,00 |
| Licenças e ferramentas | IDE / editor de código | R$ 0,00 |
| Licenças e ferramentas | GitHub e GitHub Actions (CI) | R$ 0,00 |
| Licenças e ferramentas | Ferramenta de prototipação | R$ 0,00 |
| Infraestrutura | Banco de dados (SQLite em dev; PostgreSQL) e backend | R$ 0,00 |
| Infraestrutura | Publicação / hospedagem web | R$ 0,00 |
| Serviços externos | API Open-Meteo (previsão do tempo) | R$ 0,00 |
| | **Subtotal** | **R$ 0,00** |

## 5. Resumo do orçamento

| Categoria | Valor |
| :-- | --: |
| Mão de obra: atividades do cronograma (270 h) | R$ 4.050,00 |
| Mão de obra: complementos (174 h) | R$ 2.610,00 |
| Demais custos | R$ 0,00 |
| **Subtotal das estimativas** | **R$ 6.660,00** |
| Reserva de contingência (10%) | R$ 666,00 |
| **Orçamento estimado** | **R$ 7.326,00** |

Cenários: somente cronograma + contingência = R$ 4.455,00; impacto dos complementos (com contingência) = R$ 2.871,00. Esforço total: 444 h.

## 6. Orçamento ajustado ao escopo entregue (referência)

Recuperação de senha, integração de pagamento e cronômetro/comprovante (110 h, R$ 1.650,00) não foram implementados. Se essas horas não foram consumidas em outras atividades, o custo de referência fica:

| Categoria | Valor |
| :-- | --: |
| Atividades entregues (160 h) | R$ 2.400,00 |
| Complementos (174 h) | R$ 2.610,00 |
| Subtotal | R$ 5.010,00 |
| Contingência (10%) | R$ 501,00 |
| **Orçamento de referência do escopo entregue** | **R$ 5.511,00** |

O valor real depende das horas efetivamente trabalhadas, a preencher na tabela seguinte. A linha de base original (R$ 7.326,00) permanece como referência para o IDC e o IDP.

## 7. Planejado × realizado

| Indicador | Planejado | Realizado |
| :-- | :-: | :-: |
| Horas totais | 444 h | 📝 |
| Custo de mão de obra | R$ 6.660,00 | 📝 |
| Contingência utilizada | R$ 666,00 | 📝 |
| Itens removidos do escopo e economia planejada | — | 📝 |
| IDC (valor agregado ÷ custo real) | — | 📝 |
| IDP (valor agregado ÷ valor planejado) | — | 📝 |
