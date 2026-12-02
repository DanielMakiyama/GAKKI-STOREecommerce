package com.gakki.store.e2e.casos.vendas;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.BancoDeApoio;
import com.gakki.store.e2e.BaseVendasE2ETest;
import com.gakki.store.e2e.paginas.PaginaCarrinho;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.openqa.selenium.By;
import org.openqa.selenium.StaleElementReferenceException;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/*
 * RN0032 — o estoque mudou entre a adição ao carrinho e a finalização.
 *
 * A regra pede três coisas, e cada caso cobre uma parte:
 *   1. notificar o cliente da mudança na disponibilidade;
 *   2. atualizar automaticamente a quantidade no carrinho;
 *   3. remover o item que ficou indisponível, com mensagem de alerta.
 *
 * A mudança de estoque é feita direto no banco, por fora do fluxo do
 * cliente: é o que acontece numa venda no balcão ou num acerto de
 * inventário. O @BeforeEach da base já devolve o estoque do seed antes
 * de cada caso; o @AfterEach daqui faz o mesmo no fim, para o último
 * caso não deixar a demonstração com o pedal esgotado.
 */
class RN0032ValidacaoDeEstoqueTest extends BaseVendasE2ETest {

    @AfterEach
    void devolverEstoqueDoSeed() {
        BancoDeApoio.restaurarEstoqueDoSeed();
    }

    @Test
    @DisplayName("RN0032 — estoque reduzido ajusta a quantidade no carrinho e avisa o cliente")
    void estoqueReduzidoAjustaAQuantidade() {
        entrarComoCliente();
        adicionarAoCarrinho(PEDAL, 3);

        BancoDeApoio.definirEstoque(PEDAL, 1);

        irParaCarrinho();
        esperarPor(PaginaCarrinho.AVISO_AJUSTE);

        By ajuste = PaginaCarrinho.ajusteDoInstrumento(ApiDeApoio.idDoInstrumento(PEDAL));
        assertEquals("false", atributoDe(ajuste, "data-removido"),
                "com uma unidade disponível, o item deveria ficar, com a quantidade reduzida");
        assertEquals("1", atributoDe(ajuste, "data-quantidade-atual"),
                "a quantidade deveria cair para o disponível");
        assertTrue(textoDe(ajuste).contains("de 3 para 1"),
                () -> "o aviso deveria dizer de quanto para quanto: " + textoDe(ajuste));

        assertEquals(1, quantidadeDeLinhasNoCarrinho(), "o pedal continua no carrinho");
        assertValor("700.00", totalDoCarrinho(), "uma unidade de pedal, não três");

        // Não é só a tela: o carrinho foi gravado com a quantidade nova.
        assertValor("700.00", ApiDeApoio.totalDoCarrinho(token), "total gravado no servidor");

        // O aviso some quando o cliente o dispensa.
        clicar(PaginaCarrinho.BOTAO_DISPENSAR_AJUSTE);
        esperarQuantidade(PaginaCarrinho.AVISO_AJUSTE, 0);
    }

    @Test
    @DisplayName("RN0032 — item que fica sem estoque é removido do carrinho com alerta")
    void itemSemEstoqueERemovido() {
        entrarComoCliente();
        adicionarAoCarrinho(PEDAL, 1);
        adicionarAoCarrinho(CORDAS, 1);

        BancoDeApoio.definirEstoque(PEDAL, 0);

        irParaCarrinho();
        esperarPor(PaginaCarrinho.AVISO_AJUSTE);

        By ajuste = PaginaCarrinho.ajusteDoInstrumento(ApiDeApoio.idDoInstrumento(PEDAL));
        assertEquals("true", atributoDe(ajuste, "data-removido"),
                "sem unidade disponível, o item deveria ser removido");
        assertTrue(textoDe(ajuste).contains("removido"),
                () -> "o alerta deveria dizer que o item foi removido: " + textoDe(ajuste));

        // Só o item afetado sai: as cordas continuam, com o total delas.
        assertEquals(1, quantidadeDeLinhasNoCarrinho(), "só as cordas deveriam restar");
        assertValor("35.00", totalDoCarrinho(), "o total deveria ser só o das cordas");
        assertEquals(1, navegador.findElements(PaginaCarrinho.AJUSTES).size(),
                "só o pedal deveria aparecer no aviso: as cordas não mudaram");
    }

    @Test
    @DisplayName("RN0032 — estoque que muda na hora de confirmar recusa a compra e atualiza o carrinho")
    void estoqueQueMudaNaConfirmacaoAtualizaOCarrinho() {
        entrarComoCliente();
        adicionarAoCarrinho(PEDAL, 2);
        irParaCheckout();
        pagarRestanteNoCartao(0);

        // O checkout já está aberto, com o total antigo: a mudança
        // acontece entre abrir a tela e apertar "Confirmar".
        BancoDeApoio.definirEstoque(PEDAL, 1);

        String erro = confirmarEsperandoErro();
        assertTrue(erro.contains("disponibilidade em estoque mudou"),
                () -> "a recusa deveria explicar a mudança de estoque: " + erro);
        assertTrue(erro.contains("de 2 para 1"),
                () -> "a mensagem deveria dizer o que mudou: " + erro);

        // A recusa não desfez o ajuste: a tela relê o carrinho e mostra
        // o subtotal novo, para o cliente revisar antes de confirmar.
        espera.until(nav -> {
            try {
                return subtotalDoCheckout().compareTo(new BigDecimal("700.00")) == 0;
            } catch (StaleElementReferenceException elementoTrocado) {
                return false;
            }
        });
        assertValor("700.00", ApiDeApoio.totalDoCarrinho(token),
                "o carrinho deveria estar gravado com a quantidade ajustada");
    }
}
