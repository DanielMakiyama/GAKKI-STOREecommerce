package com.gakki.store.service.ia;

import com.gakki.store.domain.vendas.Instrumento;

import java.math.BigDecimal;
import java.util.List;

// Catálogo pequeno e fixo para os testes de unidade do chat: os dois
// componentes recebem o catálogo pronto, então não precisam de banco.
final class CatalogoDeTeste {

    static final Instrumento PEDAL = produto("INST-0003", "Pedal Boss DS-1 Distortion", "700.00", 8);
    static final Instrumento MICROFONE = produto("INST-0027", "Microfone Audio-Technica AT2020", "700.00", 3);
    static final Instrumento STRATOCASTER = produto("INST-0001", "Guitarra Fender Player Stratocaster", "1400.00", 5);
    static final Instrumento TELECASTER_ESGOTADA = produto("INST-0006", "Guitarra Fender Telecaster", "1680.00", 0);

    static final List<Instrumento> CATALOGO = List.of(PEDAL, MICROFONE, STRATOCASTER, TELECASTER_ESGOTADA);

    private static Instrumento produto(String codigo, String nome, String preco, int estoque) {
        Instrumento instrumento = new Instrumento();
        instrumento.setCodigo(codigo);
        instrumento.setNome(nome);
        instrumento.setValorVenda(new BigDecimal(preco));
        instrumento.setQuantidadeEstoque(estoque);
        return instrumento;
    }

    private CatalogoDeTeste() {
    }
}
