const CORS = {
  'access-control-allow-origin': '*',
  'access-control-allow-headers': '*',
  'access-control-allow-methods': 'GET,POST,PATCH,OPTIONS',
};

export const json = (body, statusCode = 200) => ({ statusCode, body, headers: CORS });

export const QUADRAS = [
  { id: 1, nome: 'Quadra Central', tipo_piso: 'Saibro', valor_hora: '50.00', ativa: true },
  { id: 2, nome: 'Quadra Rápida', tipo_piso: 'Rápida', valor_hora: '60.00', ativa: true },
  { id: 3, nome: 'Quadra Inativa', tipo_piso: 'Grama', valor_hora: '70.00', ativa: false },
];

export function agendamentoFake(extra = {}) {
  return {
    id: 42,
    quadra: 1,
    quadra_nome: 'Quadra Central',
    nome_cliente: 'Maria Souza',
    telefone_cliente: '31999998888',
    data: '2030-01-01',
    horario_inicio: '17:00:00',
    status: 'PENDENTE',
    ...extra,
  };
}

// Responde os preflights de CORS (POST/PATCH com JSON e Authorization)
export function stubCors() {
  cy.intercept({ method: 'OPTIONS', url: '**/api/**' }, { statusCode: 204, headers: CORS });
}

// Endpoints públicos usados pela tela do cliente
export function stubApiPublica({ quadras = QUADRAS, ocupados = [] } = {}) {
  cy.intercept({ method: 'GET', pathname: '/api/quadras/' }, json(quadras)).as('getQuadras');
  cy.intercept(
    { method: 'GET', pathname: '/api/agendamentos/horarios-ocupados/' },
    json({ horarios_ocupados: ocupados }),
  ).as('getOcupados');
}