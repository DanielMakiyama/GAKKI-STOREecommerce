package com.gakki.store.domain.vendas.enums;

// RN0015 — categoria obrigatória de toda inativação manual.
//
// FORA_DE_MERCADO é também a única categoria da inativação automática
// (RN0016). Os valores são os mesmos do CHECK da tabela
// historico_status_instrumento (V20).
public enum CategoriaInativacao {

    FORA_DE_MERCADO("Fora de mercado"),
    DESCONTINUADO("Descontinuado pelo fabricante"),
    DEFEITO_OU_RECALL("Defeito ou recall"),
    CADASTRO_INCORRETO("Cadastro incorreto"),
    OUTRO("Outro motivo");

    private final String rotulo;

    CategoriaInativacao(String rotulo) {
        this.rotulo = rotulo;
    }

    public String getRotulo() {
        return rotulo;
    }
}
