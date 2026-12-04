package com.gakki.store.e2e.paginas;

import org.openqa.selenium.By;

// Aba "Instrumentos" do painel administrativo (RF0011 a RF0016).
public final class PaginaInstrumentos {

    public static final By ABA = By.cssSelector("[data-aba='instrumentos']");
    public static final By PAINEL = By.cssSelector("[data-testid='gerenciar-instrumentos']");

    public static final By MENSAGEM = By.cssSelector("[data-testid='mensagem-instrumentos']");
    public static final By ERRO_LISTA = By.cssSelector("[data-testid='erro-instrumentos']");

    // Botões do topo
    public static final By BOTAO_NOVO = By.cssSelector("[data-testid='btn-novo-instrumento']");
    public static final By BOTAO_INATIVACAO_AUTOMATICA = By.cssSelector("[data-testid='btn-inativacao-automatica']");
    public static final By RESULTADO_AUTOMATICA = By.cssSelector("[data-testid='resultado-inativacao-automatica']");

    // RF0015 — filtros
    public static final By FILTRO_CODIGO = By.cssSelector("[data-testid='filtro-inst-codigo']");
    public static final By FILTRO_NOME = By.cssSelector("[data-testid='filtro-inst-nome']");
    public static final By FILTRO_CODIGO_BARRAS = By.cssSelector("[data-testid='filtro-inst-codigo-barras']");
    public static final By FILTRO_FABRICANTE = By.cssSelector("[data-testid='filtro-inst-fabricante']");
    public static final By FILTRO_CATEGORIA = By.cssSelector("[data-testid='filtro-inst-categoria']");
    public static final By FILTRO_STATUS = By.cssSelector("[data-testid='filtro-inst-status']");
    public static final By BOTAO_FILTRAR = By.cssSelector("[data-testid='btn-filtrar-instrumentos']");
    public static final By BOTAO_LIMPAR = By.cssSelector("[data-testid='btn-limpar-filtros-instrumentos']");
    public static final By LINHAS = By.cssSelector("tr[data-testid='linha-instrumento']");

    // RF0011 e RF0014 — formulário
    public static final By FORMULARIO = By.cssSelector("[data-testid='form-instrumento']");
    public static final By NOME = By.cssSelector("[data-testid='inst-nome']");
    public static final By DESCRICAO = By.cssSelector("[data-testid='inst-descricao']");
    public static final By FABRICANTE = By.cssSelector("[data-testid='inst-fabricante']");
    public static final By GRUPO = By.cssSelector("[data-testid='inst-grupo']");
    public static final By ANO = By.cssSelector("[data-testid='inst-ano']");
    public static final By CODIGO_BARRAS = By.cssSelector("[data-testid='inst-codigo-barras']");
    public static final By PESO = By.cssSelector("[data-testid='inst-peso']");
    public static final By ALTURA = By.cssSelector("[data-testid='inst-altura']");
    public static final By LARGURA = By.cssSelector("[data-testid='inst-largura']");
    public static final By PROFUNDIDADE = By.cssSelector("[data-testid='inst-profundidade']");
    public static final By VALOR_VENDA = By.cssSelector("[data-testid='inst-valor-venda']");
    public static final By VALOR_MINIMO = By.cssSelector("[data-testid='valor-minimo']");
    public static final By BOTAO_SALVAR = By.cssSelector("[data-testid='btn-salvar-instrumento']");
    public static final By ERRO_FORMULARIO = By.cssSelector("[data-testid='erro-instrumento']");

    // RN0014 — autorização do gerente
    public static final By BLOCO_GERENTE = By.cssSelector("[data-testid='bloco-autorizacao-gerente']");
    public static final By GERENTE_EMAIL = By.cssSelector("[data-testid='gerente-email']");
    public static final By GERENTE_SENHA = By.cssSelector("[data-testid='gerente-senha']");

    // RF0012, RF0016, RN0015, RN0017 — mudança de status
    public static final By FORM_STATUS = By.cssSelector("[data-testid='form-status-instrumento']");
    public static final By STATUS_CATEGORIA = By.cssSelector("[data-testid='status-categoria']");
    public static final By STATUS_JUSTIFICATIVA = By.cssSelector("[data-testid='status-justificativa']");
    public static final By BOTAO_CONFIRMAR_STATUS = By.cssSelector("[data-testid='btn-confirmar-status']");
    public static final By ERRO_STATUS = By.cssSelector("[data-testid='erro-status-instrumento']");

    // Histórico
    public static final By HISTORICO = By.cssSelector("[data-testid='historico-status']");
    public static final By ITENS_HISTORICO = By.cssSelector("[data-testid='historico-item']");

    private PaginaInstrumentos() {
    }

    public static By linha(String codigo) {
        return By.cssSelector("tr[data-testid='linha-instrumento'][data-codigo='" + codigo + "']");
    }

    public static By botaoAlterar(String codigo) {
        return By.cssSelector("tr[data-codigo='" + codigo + "'] [data-testid='btn-editar-instrumento']");
    }

    public static By botaoStatus(String codigo) {
        return By.cssSelector("tr[data-codigo='" + codigo + "'] [data-testid='btn-status-instrumento']");
    }

    public static By botaoHistorico(String codigo) {
        return By.cssSelector("tr[data-codigo='" + codigo + "'] [data-testid='btn-historico-instrumento']");
    }

    public static By categoria(String nome) {
        return By.cssSelector("[data-testid='inst-categoria'][data-categoria='" + nome + "']");
    }

    public static By inativadoAutomaticamente(String codigo) {
        return By.cssSelector("[data-testid='inativado-automaticamente'][data-codigo='" + codigo + "']");
    }
}
