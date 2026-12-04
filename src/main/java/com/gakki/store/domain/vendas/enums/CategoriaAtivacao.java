package com.gakki.store.domain.vendas.enums;

// RN0017 — categoria obrigatória de toda ativação. Os valores são os
// mesmos do CHECK da tabela historico_status_instrumento (V20).
public enum CategoriaAtivacao {

    RETORNO_AO_MERCADO("Retorno ao mercado"),
    REPOSICAO_DE_ESTOQUE("Reposição de estoque"),
    CADASTRO_CORRIGIDO("Cadastro corrigido"),
    OUTRO("Outro motivo");

    private final String rotulo;

    CategoriaAtivacao(String rotulo) {
        this.rotulo = rotulo;
    }

    public String getRotulo() {
        return rotulo;
    }
}
