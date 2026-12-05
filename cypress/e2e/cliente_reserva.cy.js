import { agendamentoFake, json, stubApiPublica, stubCors } from '../support/api';

describe('Cliente: listagem de quadras e reserva', () => {
  beforeEach(() => {
    stubCors();
  });

  it('lista apenas as quadras ativas', () => {
    stubApiPublica();
    cy.abrirApp();
    cy.wait('@getQuadras');

    cy.flt('Quadra Central', { exact: false });
    cy.flt('Quadra Rápida', { exact: false });
    cy.fltAusente('Quadra Inativa', { exact: false });
  });

  it('avisa quando não há quadras ativas', () => {
    stubApiPublica({ quadras: [] });
    cy.abrirApp();

    cy.flt('Nenhuma quadra ativa foi encontrada.', { exact: false });
  });

  it('mostra "Tentar novamente" quando a API falha e recupera ao repetir', () => {
    stubCors();
    cy.intercept({ method: 'GET', pathname: '/api/quadras/' }, json({ detail: 'erro' }, 500)).as('falha');
    cy.intercept({ method: 'GET', pathname: '/api/agendamentos/horarios-ocupados/' }, json({ horarios_ocupados: [] }));
    cy.abrirApp();
    cy.wait('@falha');

    cy.flt('Tentar novamente', { exact: false });

    // agora a API "volta"
    cy.intercept({ method: 'GET', pathname: '/api/quadras/' }, json([
      { id: 1, nome: 'Quadra Central', tipo_piso: 'Saibro', valor_hora: '50.00', ativa: true },
    ])).as('recuperada');
    cy.fltClick('Tentar novamente', { exact: false });
    cy.wait('@recuperada');

    cy.flt('Quadra Central', { exact: false });
  });

  it('mostra horário ocupado como indisponível', () => {
    stubApiPublica({ ocupados: ['17:00:00'] });
    cy.abrirApp();
    cy.wait('@getOcupados');

    cy.flt('17:00 até 18:00', { exact: false }).should('have.attr', 'aria-disabled', 'true');
  });

  describe('formulário de reserva', () => {
    beforeEach(() => {
      stubApiPublica();
      cy.abrirApp();
      cy.wait('@getQuadras');
      cy.fltRolarAteReserva();
      cy.fltClick('Continuar reserva', { exact: false });
      cy.flt('Dados para reserva');
    });

    it('valida campos vazios', () => {
      cy.fltClick('Enviar reserva');

      cy.flt('Informe seu nome completo.');
      cy.flt('Informe um telefone válido com DDD.');
    });

    it('exige nome e sobrenome e telefone com DDD', () => {
      cy.fltType('Nome completo', 'Maria');
      cy.fltType('Telefone com DDD', '123');
      cy.fltClick('Enviar reserva');

      cy.flt('Informe seu nome e sobrenome.');
      cy.flt('Informe um telefone válido com DDD.');
    });

    it('rejeita números no nome', () => {
      cy.fltType('Nome completo', 'Maria 123');
      cy.fltType('Telefone com DDD', '31999998888');
      cy.fltClick('Enviar reserva');

      cy.flt('O nome não deve conter números.');
    });

    it('não envia nada ao cancelar', () => {
      cy.intercept({ method: 'POST', pathname: '/api/agendamentos/' }, json(agendamentoFake(), 201)).as('post');

      cy.fltClick('Cancelar');
      cy.fltAusente('Dados para reserva');
      cy.get('@post.all').should('have.length', 0);
    });
  });

  describe('fluxo completo', () => {
    beforeEach(() => {
      stubApiPublica();
      cy.abrirApp();
      cy.wait('@getQuadras');
    });

    function preencherEEnviar() {
      cy.fltRolarAteReserva();
      cy.fltClick('Continuar reserva', { exact: false });
      cy.flt('Dados para reserva');
      cy.fltType('Nome completo', 'Maria Souza');
      cy.fltType('Telefone com DDD', '(31) 99999-8888');
      cy.fltClick('Enviar reserva');
    }

    it('reserva com sucesso e envia os dados corretos para a API', () => {
      cy.intercept({ method: 'POST', pathname: '/api/agendamentos/' }, (req) => {
        req.reply(json(agendamentoFake({ data: req.body.data }), 201));
      }).as('post');

      preencherEEnviar();

      cy.wait('@post').its('request.body').should((body) => {
        expect(body).to.include({
          quadra: 1,
          nome_cliente: 'Maria Souza',
          telefone_cliente: '31999998888', // só dígitos
        });
        expect(body.horario_inicio).to.match(/^17:00/);
        expect(body.data).to.match(/^\d{4}-\d{2}-\d{2}$/);
      });

      cy.flt('Solicitação registrada!');
      cy.flt('Código: 42', { exact: false });
      cy.flt('Status: PENDENTE', { exact: false });
      cy.fltClick('Entendi');
    });

    it('mostra "Reserva confirmada!" quando o status é CONFIRMADO', () => {
      cy.intercept(
        { method: 'POST', pathname: '/api/agendamentos/' },
        json(agendamentoFake({ status: 'CONFIRMADO' }), 201),
      );

      preencherEEnviar();

      cy.flt('Reserva confirmada!');
    });

    it('mostra erro quando o backend recusa a reserva', () => {
      cy.intercept(
        { method: 'POST', pathname: '/api/agendamentos/' },
        json({ detail: 'Horário indisponível.' }, 400),
      );

      preencherEEnviar();

      cy.flt('Não foi possível realizar a reserva');
      cy.fltClick('Fechar');
    });

    it('mostra erro de conexão quando o servidor está fora do ar', () => {
      cy.intercept({ method: 'POST', pathname: '/api/agendamentos/' }, { forceNetworkError: true });

      preencherEEnviar();

      cy.flt('Não foi possível realizar a reserva');
      cy.flt('Não foi possível conectar ao servidor', { exact: false });
    });
  });
});