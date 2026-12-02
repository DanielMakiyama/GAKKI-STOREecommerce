package com.gakki.store.e2e.casos.vendas;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.BancoDeApoio;
import com.gakki.store.e2e.BaseVendasE2ETest;
import com.gakki.store.e2e.paginas.PaginaAdminVendas;
import com.gakki.store.e2e.paginas.PaginaPedidos;
import com.gakki.store.e2e.paginas.PaginaTrocas;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;

/*
 * Negativa do pedido de troca — extensão da RF0042, com a notificação da
 * RN0046 e a volta da compra para ENTREGUE (RN0041, RN0043).
 *
 * Classe própria, e não mais casos no RF0041TrocaTest, porque a negativa
 * não está no DRS: ela entrou pelo roteiro da entrega final ("aprovar ou
 * negar"), e ficar separada deixa isso visível na lista de suítes.
 */
class RF0042NegarTrocaTest extends BaseVendasE2ETest {

    private static final String MOTIVO = "Produto com sinais de uso, fora das condições de troca";

    @Test
    @DisplayName("RF0042 (extensão), RN0046 — administrador nega com motivo, cliente é notificado e pode pedir de novo")
    void administradorNegaComMotivoEClienteENotificado() {
        TrocaPreparada troca = trocaSolicitada(PEDAL);
        int notificacoesAntes = ApiDeApoio.quantidadeDeNotificacoes(token);

        entrarComoAdministradorEm(PaginaAdminVendas.ABA_TROCAS);
        esperarPor(PaginaAdminVendas.trocaDeNumero(troca.numero()));

        clicar(PaginaAdminVendas.botaoNegar(troca.numero()));
        preencher(PaginaAdminVendas.campoMotivoDaNegativa(troca.numero()), MOTIVO);
        clicar(PaginaAdminVendas.botaoConfirmarNegativa(troca.numero()));
        esperarAtributo(PaginaAdminVendas.trocaDeNumero(troca.numero()), "data-status", "TROCA_NEGADA");

        assertTrue(textoDe(PaginaAdminVendas.motivoDaNegativa(troca.numero())).contains(MOTIVO),
                "o cartão da troca deveria mostrar o motivo ao administrador");
        assertEquals("TROCA_NEGADA", BancoDeApoio.statusDaTroca(troca.numero()),
                "status gravado, não só exibido");
        assertEquals(MOTIVO, BancoDeApoio.motivoDaNegativa(troca.numero()),
                "o motivo deveria estar gravado na troca");
        assertEquals(notificacoesAntes + 1, ApiDeApoio.quantidadeDeNotificacoes(token),
                "a negativa deveria gerar uma notificação ao cliente (RN0046)");

        // O pedido tinha um item só: a troca abrangia a compra inteira e
        // o tinha levado a EM_TROCA. Negada, a compra volta ao estado real.
        assertEquals("ENTREGUE", ApiDeApoio.statusDoPedido(token, troca.pedido()),
                "com a troca negada, o pedido deveria voltar a ENTREGUE");

        // O cliente vê a negativa e o motivo, no cartão e na notificação.
        entrarComoCliente();
        irParaTrocas();
        esperarPor(PaginaTrocas.motivoDaTroca(troca.numero()));

        assertEquals("TROCA_NEGADA", atributoDe(PaginaTrocas.trocaDeNumero(troca.numero()), "data-status"),
                "a troca deveria aparecer negada ao cliente");
        assertTrue(textoDe(PaginaTrocas.motivoDaTroca(troca.numero())).contains(MOTIVO),
                "o cliente deveria ver o motivo informado pela loja");

        List<String> mensagens = navegador.findElements(PaginaTrocas.NOTIFICACOES)
                .stream().map(elemento -> elemento.getText()).toList();
        assertTrue(mensagens.stream().anyMatch(m -> m.contains(troca.numero()) && m.contains(MOTIVO)),
                () -> "nenhuma notificação cita a troca " + troca.numero() + " com o motivo: " + mensagens);

        // Os itens foram liberados: o pedido volta a oferecer a troca, e
        // uma nova solicitação é aceita (RN0043).
        irParaPedidos();
        esperarPor(PaginaPedidos.painelDeTroca(troca.pedido()));

        String novaTroca = ApiDeApoio.solicitarTroca(token, troca.pedidoId(), troca.itemPedidoId(), 1);
        assertEquals("EM_TROCA", BancoDeApoio.statusDaTroca(novaTroca),
                "depois da negativa, o mesmo item pode ser solicitado de novo");

        BancoDeApoio.reporEstoque(PEDAL, 1);
    }

    @Test
    @DisplayName("RF0042 (extensão) — a negativa exige motivo e pode ser cancelada")
    void negativaExigeMotivo() {
        TrocaPreparada troca = trocaSolicitada(CORDAS);

        entrarComoAdministradorEm(PaginaAdminVendas.ABA_TROCAS);
        esperarPor(PaginaAdminVendas.trocaDeNumero(troca.numero()));

        clicar(PaginaAdminVendas.botaoNegar(troca.numero()));
        esperarPor(PaginaAdminVendas.campoMotivoDaNegativa(troca.numero()));

        assertFalse(navegador.findElement(PaginaAdminVendas.botaoConfirmarNegativa(troca.numero())).isEnabled(),
                "sem motivo, a confirmação deveria estar desabilitada");

        preencher(PaginaAdminVendas.campoMotivoDaNegativa(troca.numero()), "   ");
        assertFalse(navegador.findElement(PaginaAdminVendas.botaoConfirmarNegativa(troca.numero())).isEnabled(),
                "só espaços não contam como motivo");

        // A tela não é a única barreira: o backend recusa do mesmo jeito
        // quem chamar a API direto.
        String tokenAdmin = ApiDeApoio.tokenDoAdministrador();
        long trocaId = ApiDeApoio.idDaTroca(token, troca.numero());
        assertEquals(400, ApiDeApoio.statusAoNegarTroca(tokenAdmin, trocaId, "   "),
                "motivo em branco deveria ser recusado pela API");
        assertEquals(400, ApiDeApoio.statusAoNegarTroca(tokenAdmin, trocaId, "x".repeat(181)),
                "motivo acima de 180 caracteres deveria ser recusado pela API");

        // Cancelar fecha o campo e devolve as ações, sem gravar nada.
        clicar(PaginaAdminVendas.botaoCancelarNegativa(troca.numero()));
        esperarPor(PaginaAdminVendas.botaoAutorizar(troca.numero()));
        assertTrue(navegador.findElements(PaginaAdminVendas.formularioDeNegativa(troca.numero())).isEmpty(),
                "o campo do motivo deveria fechar ao cancelar");

        assertEquals("EM_TROCA", BancoDeApoio.statusDaTroca(troca.numero()),
                "nenhuma tentativa recusada deveria mudar a troca");
        assertNull(BancoDeApoio.motivoDaNegativa(troca.numero()),
                "nenhum motivo deveria ter sido gravado");

        BancoDeApoio.reporEstoque(CORDAS, 1);
    }

    @Test
    @DisplayName("RF0042 (extensão) — troca já autorizada não pode mais ser negada")
    void trocaAutorizadaNaoPodeSerNegada() {
        TrocaPreparada troca = trocaSolicitada(PEDAL);
        String tokenAdmin = ApiDeApoio.tokenDoAdministrador();
        long trocaId = ApiDeApoio.idDaTroca(token, troca.numero());
        ApiDeApoio.autorizarTroca(tokenAdmin, trocaId);

        entrarComoAdministradorEm(PaginaAdminVendas.ABA_TROCAS);
        esperarAtributo(PaginaAdminVendas.trocaDeNumero(troca.numero()), "data-status", "TROCA_AUTORIZADA");

        assertTrue(navegador.findElements(PaginaAdminVendas.botaoNegar(troca.numero())).isEmpty(),
                "depois da autorização, a tela não deveria oferecer a negativa");

        // Autorizada, o cliente já foi instruído a enviar os itens (RN0046):
        // voltar atrás ali seria outra regra, e o backend responde conflito.
        assertEquals(409, ApiDeApoio.statusAoNegarTroca(tokenAdmin, trocaId, MOTIVO),
                "negar uma troca autorizada deveria ser recusado com conflito");
        assertEquals("TROCA_AUTORIZADA", BancoDeApoio.statusDaTroca(troca.numero()),
                "a troca deveria continuar autorizada");
        assertNull(BancoDeApoio.motivoDaNegativa(troca.numero()),
                "nenhum motivo deveria ter sido gravado");

        BancoDeApoio.reporEstoque(PEDAL, 1);
    }

    // ------------------------------------------------------------
    // Preparo
    // ------------------------------------------------------------

    /** O que os casos precisam da troca preparada: ela e a compra de onde veio. */
    private record TrocaPreparada(String numero, String pedido, long pedidoId, long itemPedidoId) {
    }

    /** Compra entregue, um item, com a troca já solicitada pela API. */
    private TrocaPreparada trocaSolicitada(String codigoDoInstrumento) {
        String numeroDoPedido = pedidoEntregue(codigoDoInstrumento, 1);
        long pedidoId = ApiDeApoio.idDoPedido(token, numeroDoPedido);
        long itemPedidoId = ApiDeApoio.idsDosItens(token, numeroDoPedido).get(0);

        String numeroDaTroca = ApiDeApoio.solicitarTroca(token, pedidoId, itemPedidoId, 1);
        return new TrocaPreparada(numeroDaTroca, numeroDoPedido, pedidoId, itemPedidoId);
    }
}
