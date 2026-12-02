package com.gakki.store.dto.response;

// RN0032 — uma mudança que o sistema fez no carrinho porque o estoque
// mudou depois da adição. A tela usa a lista para avisar o cliente:
// quantidade reduzida ao disponível, ou item removido (removido = true,
// quantidadeAtual = 0).
public record AjusteEstoqueResponse(
        Long instrumentoId,
        String nomeInstrumento,
        Integer quantidadeAnterior,
        Integer quantidadeAtual,
        boolean removido) {
}
