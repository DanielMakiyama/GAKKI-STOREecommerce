package com.gakki.store.e2e.paginas;

import org.openqa.selenium.By;

// Aba "Entrada de estoque" do painel administrativo (RF0051, RF0052).
public final class PaginaEstoque {

    public static final By ABA = By.cssSelector("[data-aba='estoque']");

    public static final By INSTRUMENTO = By.cssSelector("[data-testid='estoque-instrumento']");
    public static final By QUANTIDADE = By.cssSelector("[data-testid='estoque-quantidade']");
    public static final By CUSTO = By.cssSelector("[data-testid='estoque-custo']");
    public static final By FORNECEDOR = By.cssSelector("[data-testid='estoque-fornecedor']");
    public static final By DATA = By.cssSelector("[data-testid='estoque-data']");
    public static final By BOTAO_REGISTRAR = By.cssSelector("[data-testid='btn-registrar-entrada']");

    /** Cartão que aparece depois do registro; traz data-quantidade-estoque e data-valor-venda. */
    public static final By RESULTADO = By.cssSelector("[data-testid='resultado-entrada']");
    public static final By ERRO = By.cssSelector("[data-testid='erro-estoque']");

    /** A opção do instrumento na lista, pelo código INST-0000. */
    public static By opcaoDoInstrumento(String codigo) {
        return By.cssSelector("[data-testid='estoque-instrumento'] option[data-codigo='" + codigo + "']");
    }

    private PaginaEstoque() {
    }
}
