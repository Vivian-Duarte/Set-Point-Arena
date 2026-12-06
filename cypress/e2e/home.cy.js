describe("Tela Inicial - Quadras de Tênis", () => {
  it("deve carregar a aplicação com sucesso", () => {
    cy.visit("/");
    cy.get("flutter-view, flt-glass-pane", { timeout: 15000 }).should("exist");
  });
});