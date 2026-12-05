import { agendamentoFake, json, stubApiPublica, stubCors } from '../support/api';

describe('Cliente: cancelamento da reserva', () => {
  beforeEach(() => {
    stubCors();
    stubApiPublica();
    cy.intercept({ method: 'POST', pathname: '/api/agendamentos/' }, json(agendamentoFake(), 201));
    cy.abrirApp();
    cy.wait('@getQuadras');

    cy.fltRolarAteReserva();
    cy.fltClick('Continuar reserva', { exact: false });
    cy.flt('Dados para reserva');
    cy.fltType('Nome completo', 'Maria Souza');
    cy.fltType('Telefone com DDD', '31999998888');
    cy.fltClick('Enviar reserva');
    cy.flt('Solicitação registrada!');
    cy.fltClick('Entendi');
    cy.flt('Sua reserva:', { exact: false }); // a faixa nova
  });
  
  it('cancela a reserva enviando o telefone do cliente', () => {
    cy.intercept(
      { method: 'POST', pathname: '/api/agendamentos/42/cancelar/' },
      json(agendamentoFake({ status: 'CANCELADO' })),
    ).as('cancelar');

    cy.fltClick('Cancelar reserva');
    cy.flt('Cancelar reserva?');
    cy.fltClick('Cancelar reserva', { index: -1 }); // botão de confirmar

    cy.wait('@cancelar').its('request.body').should('deep.equal', {
      telefone_cliente: '31999998888',
    });
    cy.flt('Reserva cancelada com sucesso.');
  });

  it('desistir do cancelamento não chama a API', () => {
    cy.intercept({ method: 'POST', pathname: '/api/agendamentos/42/cancelar/' }, json({})).as('cancelar');

    cy.fltClick('Cancelar reserva');
    cy.flt('Cancelar reserva?');
    cy.fltClick('Voltar');

    cy.get('@cancelar.all').should('have.length', 0);
  });

  it('mostra erro quando o backend recusa (ex.: 401 sem a mudança do backend)', () => {
    cy.intercept(
      { method: 'POST', pathname: '/api/agendamentos/42/cancelar/' },
      json({ detail: 'As credenciais de autenticação não foram fornecidas.' }, 401),
    );

    cy.fltClick('Cancelar reserva');
    cy.flt('Cancelar reserva?');
    cy.fltClick('Cancelar reserva', { index: -1 });

    cy.flt('Não foi possível cancelar');
  });
});