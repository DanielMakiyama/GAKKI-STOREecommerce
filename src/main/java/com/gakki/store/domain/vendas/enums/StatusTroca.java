package com.gakki.store.domain.vendas.enums;

/*
 * Ciclo de vida do pedido de troca (RN0041, RN0042).
 *
 * Os três primeiros nomes são os do DRS, não os do protótipo do front,
 * que trabalhava com seis estados (TROCA_SOLICITADA, ITEM_ENVIADO,
 * ITEM_RECEBIDO e companhia). Vale a mesma decisão tomada no status do
 * pedido: o DRS é a fonte da especificação, e o front se ajusta ao
 * backend, não o contrário.
 *
 *   EM_TROCA          solicitada pelo cliente (RF0041, RN0041)
 *   TROCA_AUTORIZADA  autorizada pelo administrador (RF0042)
 *   TROCADO           item recebido e cupom emitido (RF0044, RN0042, RF0045)
 *   TROCA_NEGADA      negada pelo administrador, com motivo (extensão da RF0042)
 *
 * TROCA_NEGADA não está no DRS: a RF0042 só descreve a autorização. Ele
 * entrou porque o roteiro da entrega final pede que o sistema permita
 * "aprovar ou negar" a troca. É estado final, alcançável apenas a partir
 * de EM_TROCA (V19__troca_negada.sql).
 */
public enum StatusTroca {
    EM_TROCA,
    TROCA_AUTORIZADA,
    TROCADO,
    TROCA_NEGADA
}
