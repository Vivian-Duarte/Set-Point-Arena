import { QUADRAS, agendamentoFake, json, stubApiPublica, stubCors } from '../support/api';

const TOKEN = 'token-de-teste-123';

function abrirLogin() {
  cy.fltClick('Área do proprietário', { exact: false });
  cy.flt('Bem-vindo de volta.');
}

function preencherLogin(usuario, senha) {
  if (usuario) cy.fltType('proprietario', usuario); // hint do campo de usuário
  if (senha) cy.fltType('Sua senha', senha);
  cy.fltClick('Entrar na plataforma', { exact: false });
}

describe('Proprietário: login', () => {
  beforeEach(() => {
    stubCors();
    stubApiPublica();
    cy.abrirApp();
    cy.wait('@getQuadras');
    abrirLogin();
  });

  it('exige usuário e senha', () => {
    preencherLogin();
    cy.flt('Preencha o usuário e a senha.');
  });

  it('mostra erro com credenciais incorretas', () => {
    cy.intercept({ method: 'POST', pathname: '/api/auth/login/' }, json({ detail: 'x' }, 401)).as('login');

    preencherLogin('admin', 'senha-errada');

    cy.wait('@login');
    cy.flt('Usuário ou senha incorretos.');
  });

  it('mostra erro de conexão quando o servidor está fora do ar', () => {
    cy.intercept({ method: 'POST', pathname: '/api/auth/login/' }, { forceNetworkError: true });

    preencherLogin('admin', 'qualquer');

    cy.flt('Não foi possível conectar ao servidor', { exact: false });
  });

  it('entra no painel com credenciais válidas e volta ao sair', () => {
    cy.intercept({ method: 'POST', pathname: '/api/auth/login/' }, json({ token: TOKEN })).as('login');

    preencherLogin('admin', 'senha123');

    cy.wait('@login').its('request.body').should('deep.equal', {
      username: 'admin',
      password: 'senha123',
    });

    // o painel recarrega as quadras já autenticado
    cy.wait('@getQuadras').its('request.headers.authorization').should('eq', `Token ${TOKEN}`);

    cy.flt('Painel do proprietário');
    cy.flt('Gerenciamento de quadras');

    cy.intercept(
      { method: 'POST', pathname: '/api/auth/logout/' },
      json({ detail: 'Logout realizado com sucesso.' }),
    ).as('logout');

    cy.fltClick('Sair', { exact: false });

    cy.wait('@logout')
      .its('request.headers.authorization')
      .should('eq', `Token ${TOKEN}`);

    cy.flt('Área do proprietário', { exact: false });
  });

  it('permite tentar novamente quando o logout falha', () => {
    cy.intercept(
      { method: 'POST', pathname: '/api/auth/login/' },
      json({ token: TOKEN }),
    ).as('login');

    preencherLogin('admin', 'senha123');

    cy.wait('@login');
    cy.flt('Painel do proprietário');

    cy.intercept(
      { method: 'POST', pathname: '/api/auth/logout/' },
      json({ detail: 'Server error' }, 500),
    ).as('logoutFalha');

    cy.fltClick('Sair', { exact: false });

    cy.wait('@logoutFalha');

    cy.flt('Não foi possível encerrar a sessão. Tente novamente.');
    cy.flt('Painel do proprietário');

    cy.intercept(
      { method: 'POST', pathname: '/api/auth/logout/' },
      json({ detail: 'Invalid token.' }, 401),
    ).as('logoutNovaTentativa');

    cy.fltClick('Sair', { exact: false });

    cy.wait('@logoutNovaTentativa')
      .its('request.headers.authorization')
      .should('eq', `Token ${TOKEN}`);

    cy.flt('Área do proprietário', { exact: false });
  });

  it('mostra erro de conexão quando o logout falha', () => {
    cy.intercept(
      { method: 'POST', pathname: '/api/auth/login/' },
      json({ token: TOKEN }),
    ).as('login');

    preencherLogin('admin', 'senha123');

    cy.wait('@login');
    cy.flt('Painel do proprietário');

    cy.intercept(
      { method: 'POST', pathname: '/api/auth/logout/' },
      { forceNetworkError: true },
    );

    cy.fltClick('Sair', { exact: false });

    cy.flt('Não foi possível conectar ao servidor. Tente novamente.');
    cy.flt('Painel do proprietário');
    cy.flt('Sair', { exact: true });
  });
});

describe('Proprietário: gerenciamento de quadras', () => {
  beforeEach(() => {
    stubCors();
    stubApiPublica();
    cy.intercept({ method: 'POST', pathname: '/api/auth/login/' }, json({ token: TOKEN })).as('login');

    cy.abrirApp();
    cy.wait('@getQuadras');
    abrirLogin();
    preencherLogin('admin', 'senha123');
    cy.wait('@login');
    cy.flt('Gerenciamento de quadras');
  });

  it('mostra os totais e as quadras (ativas e inativas)', () => {
    cy.flt('Total de quadras', { exact: false });
    cy.flt('Quadras ativas', { exact: false });
    cy.flt('Quadras inativas', { exact: false });

    cy.flt('Quadra Central', { exact: false });
    cy.flt('Quadra Inativa', { exact: false });
    cy.flt('Tipo de piso: Saibro', { exact: false });
  });

  it('navega pelas abas de agendamentos e relatórios', () => {
    cy.intercept({ method: 'GET', pathname: '/api/agendamentos/' }, json([
      agendamentoFake({ id: 1, nome_cliente: 'Maria Souza', status: 'CONFIRMADO' }),
      agendamentoFake({ id: 2, nome_cliente: 'João Lima', status: 'PENDENTE', horario_inicio: '18:30:00' }),
    ])).as('listar');

    cy.fltClick('Agendamentos', { exact: false });

    cy.wait('@listar').its('request.headers.authorization').should('eq', `Token ${TOKEN}`);
    cy.flt('Agendamento', { exact: false });
    cy.flt('Maria Souza', { exact: false });

    cy.fltClick('Relatórios', { exact: false });

    cy.flt('Período', { exact: false });
    cy.flt('Confirmados', { exact: false });
  });

  it('valida o formulário de nova quadra', () => {
    cy.fltClick('Nova quadra', { exact: false });
    cy.fltClick('Cadastrar');

    cy.flt('Informe o nome da quadra.');
    cy.flt('Informe o tipo de piso.');
    cy.flt('Informe um valor positivo válido.');
  });

  it('cadastra uma nova quadra enviando o token', () => {
    cy.intercept({ method: 'POST', pathname: '/api/quadras/' }, json(
      { id: 9, nome: 'Quadra Nova', tipo_piso: 'Saibro', valor_hora: '80.00', ativa: true },
      201,
    )).as('criar');

    cy.fltClick('Nova quadra', { exact: false });
    cy.fltType('Nome da quadra', 'Quadra Nova');
    cy.fltType('Tipo de piso', 'Saibro');
    cy.fltType('Valor por hora', '80,00');
    cy.fltClick('Cadastrar');

    cy.wait('@criar').then(({ request }) => {
      expect(request.headers.authorization).to.eq(`Token ${TOKEN}`);
      expect(request.body).to.deep.include({
        nome: 'Quadra Nova',
        tipo_piso: 'Saibro',
        valor_hora: '80.00',
        ativa: true,
      });
    });

    cy.flt('Quadra cadastrada com sucesso!');
    cy.fltClick('Não');
  });

  it('desativa uma quadra após confirmar', () => {
    cy.intercept({ method: 'PATCH', pathname: '/api/quadras/1/' }, json({ ...QUADRAS[0], ativa: false })).as('patch');

    cy.fltClick('Desativar'); // botão do primeiro card (Quadra Central)
    cy.flt('Desativar quadra');
    cy.fltClick('Desativar', { index: -1 }); // botão de confirmação do diálogo

    cy.wait('@patch').then(({ request }) => {
      expect(request.headers.authorization).to.eq(`Token ${TOKEN}`);
      expect(request.body).to.deep.equal({ ativa: false });
    });

    cy.flt('Quadra desativada com sucesso!');
  });

  it('não altera nada ao cancelar a confirmação', () => {
    cy.intercept({ method: 'PATCH', pathname: '/api/quadras/*/' }, json({})).as('patch');

    cy.fltClick('Desativar');
    cy.flt('Desativar quadra');
    cy.fltClick('Cancelar');

    cy.get('@patch.all').should('have.length', 0);
  });
});