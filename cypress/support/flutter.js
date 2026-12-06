const HOST = 'flt-semantics-host';
const norm = (s) => (s || '').replace(/\s+/g, ' ').trim();

function achar($host, texto, { exact = true } = {}) {
  const alvo = norm(texto);
  const bate = (valor) => {
    const v = norm(valor);
    if (!v) return false;
    return exact ? v === alvo : v.includes(alvo);
  };
  const todos = Array.from($host.find('*'));

  const porRotulo = todos.filter(
    (el) => bate(el.getAttribute('aria-label')) || bate(el.getAttribute('placeholder')),
  );
  if (porRotulo.length) return porRotulo;

  // fallback: nós folha cujo texto bate
  return todos.filter((el) => el.children.length === 0 && bate(el.textContent));
}

const escolher = (lista, index = 0) =>
  index < 0 ? lista[lista.length + index] : lista[index];

// Abre o app e liga a acessibilidade do Flutter
Cypress.Commands.add('abrirApp', () => {
  cy.visit('/');
  cy.get('flt-glass-pane', { timeout: 60000 }).should('exist');
  cy.get('flt-semantics-placeholder', { timeout: 30000 }).then(($p) => {
    $p[0].click();
  });
  cy.get(`${HOST} *`, { timeout: 30000 }).should('exist');
});

// Espera um elemento (por aria-label, placeholder ou texto) e o devolve
// opts: { exact = true, index = 0 (use -1 para o último), timeout }
Cypress.Commands.add('flt', (texto, opts = {}) => {
  const { timeout = 15000, index = 0 } = opts;
  return cy
    .get(HOST, { timeout })
    .should(($host) => {
      expect(achar($host, texto, opts).length, `elemento Flutter "${texto}"`).to.be.greaterThan(0);
    })
    .then(($host) => cy.wrap(Cypress.$(escolher(achar($host, texto, opts), index)), { log: false }));
});

Cypress.Commands.add('fltAusente', (texto, opts = {}) => {
  cy.get(HOST, { timeout: opts.timeout || 10000 }).should(($host) => {
    expect(achar($host, texto, opts).length, `"${texto}" não deveria existir`).to.equal(0);
  });
});

Cypress.Commands.add('fltClick', (texto, opts = {}) => {
  cy.flt(texto, opts).then(($el) => {
    const el = $el[0];
    el.scrollIntoView({ block: 'center', inline: 'center' });
    cy.wrap(el).click({ force: true });
  });
});

Cypress.Commands.add('fltType', (texto, valor, opts = {}) => {
  cy.flt(texto, opts).then(($el) => {
    const $campo = $el.is('input, textarea') ? $el : $el.find('input, textarea').first();
    const $alvo = $campo.length ? $campo : $el;
    cy.wrap($alvo).click({ force: true });
    cy.wrap($alvo).type(valor, { force: true, delay: 10 });
  });
});

// Depuração: imprime no console do navegador o que o Cypress enxerga
Cypress.Commands.add('fltDump', () => {
  cy.get(HOST).then(($host) => {
    const linhas = Array.from($host.find('*')).map((el) => ({
      tag: el.tagName.toLowerCase(),
      role: el.getAttribute('role'),
      label: norm(el.getAttribute('aria-label')),
      texto: norm(el.textContent).slice(0, 60),
    }));
    // eslint-disable-next-line no-console
    console.table(linhas);
  });
});

// Usa o link "Quadras" do menu para o próprio app rolar até as quadras/reserva
Cypress.Commands.add('fltRolarAteReserva', () => {
  cy.fltClick('Quadras'); // texto exato: não confunde com "Quadras disponíveis"
  cy.wait(1000);          // espera a animação de scroll
});