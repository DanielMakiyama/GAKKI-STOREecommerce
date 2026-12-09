package com.gakki.store.domain.vendas;

// RN0031 e RN0044 — o disponível não é o estoque: é o estoque menos o que
// está comprometido com outras compras.
//
// A conta fica aqui, e não no CarrinhoService, porque dois lugares precisam
// dela e não podem divergir: o carrinho, que recusa a adição quando não há
// disponível, e a vitrine, que mostra ao cliente quantas unidades ele pode
// levar. Se a vitrine contasse de outro jeito, voltaria a anunciar uma unidade
// que o carrinho recusa. Sem banco e sem Spring, para ser testada direto.

public final class Disponibilidade {

    private Disponibilidade() {
    }

    // `emCarrinhosAlheios`: unidades nos carrinhos de OUTROS clientes que
    // ainda estão dentro do prazo de bloqueio (o carrinho do próprio cliente
    // nunca desconta dele). `aguardandoAprovacao`: unidades de compras em
    // EM_PROCESSAMENTO. Pode dar negativo se o estoque foi reduzido depois
    // das reservas; quem exibe usa `paraExibir`.
    public static int calcular(boolean ativo, int estoque, long emCarrinhosAlheios, long aguardandoAprovacao) {
        // RF0012/RF0013 — instrumento inativado deixa de estar à venda:
        // conta como esgotado, mesmo com estoque físico.
        if (!ativo) {
            return 0;
        }
        return (int) (estoque - emCarrinhosAlheios - aguardandoAprovacao);
    }

    public static int paraExibir(int disponivel) {
        return Math.max(0, disponivel);
    }
}
