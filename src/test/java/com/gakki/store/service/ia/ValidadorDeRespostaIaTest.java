package com.gakki.store.service.ia;

import com.gakki.store.service.ia.ValidadorDeRespostaIa.Resultado;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.Set;

import static com.gakki.store.service.ia.CatalogoDeTeste.CATALOGO;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

// RNF0044 — terceira camada de proteção do chat: a resposta da IA é
// conferida contra o catálogo antes de chegar ao cliente. As respostas
// aqui imitam o que um modelo pequeno costuma inventar.
@DisplayName("RNF0044 — validação da resposta da IA contra o catálogo")
class ValidadorDeRespostaIaTest {

    private static final Set<BigDecimal> SEM_ORCAMENTO = Set.of();

    private final ValidadorDeRespostaIa validador = new ValidadorDeRespostaIa();

    @Test
    @DisplayName("Resposta com produto e preço do catálogo é aprovada sem mudança")
    void aprovaRespostaFielAoCatalogo() {
        String resposta = "Recomendo o Microfone Audio-Technica AT2020 [INST-0027], por R$ 700,00. "
                + "É ótimo para gravar voz.";

        Resultado resultado = validador.validar(resposta, CATALOGO, SEM_ORCAMENTO);

        assertTrue(resultado.aprovada(), () -> "deveria aprovar: " + resultado.motivo());
        assertEquals(resposta, resultado.texto());
    }

    @Test
    @DisplayName("Código de produto que não existe no catálogo reprova a resposta")
    void reprovaCodigoInventado() {
        Resultado resultado = validador.validar(
                "Recomendo a Gibson Les Paul [INST-0099], por R$ 12.000,00.", CATALOGO, SEM_ORCAMENTO);

        assertFalse(resultado.aprovada());
        assertEquals(ValidadorDeRespostaIa.RESPOSTA_SEGURA, resultado.texto(),
                "o cliente deveria receber a resposta segura, não a inventada");
    }

    @Test
    @DisplayName("Produto real fora do catálogo, com preço inventado, reprova a resposta")
    void reprovaProdutoForaDoCatalogoComPreco() {
        Resultado resultado = validador.validar(
                "Sim, temos a Gibson Les Paul por R$ 12.000,00!", CATALOGO, SEM_ORCAMENTO);

        assertFalse(resultado.aprovada());
        assertTrue(resultado.motivo().contains("preço"), resultado.motivo());
    }

    @Test
    @DisplayName("Afirmar que tem um produto sem citar nenhum do catálogo reprova a resposta")
    void reprovaDisponibilidadeInventada() {
        Resultado resultado = validador.validar(
                "Temos sim, a Gibson Les Paul está disponível na loja.", CATALOGO, SEM_ORCAMENTO);

        assertFalse(resultado.aprovada());
        assertTrue(resultado.motivo().contains("disponibilidade"), resultado.motivo());
    }

    @Test
    @DisplayName("Preço errado para um produto do catálogo reprova a resposta")
    void reprovaPrecoErradoDeProdutoReal() {
        Resultado resultado = validador.validar(
                "O Pedal Boss DS-1 Distortion [INST-0003] custa R$ 650,00.", CATALOGO, SEM_ORCAMENTO);

        assertFalse(resultado.aprovada(), "o pedal custa R$ 700,00 no catálogo");
    }

    @Test
    @DisplayName("Dizer que não temos o produto e indicar um do catálogo é aprovado, com o orçamento do cliente")
    void aprovaNegativaComAlternativaDoCatalogo() {
        String resposta = "Não temos a Gibson Les Paul, mas recomendo a Guitarra Fender Player Stratocaster "
                + "[INST-0001], por R$ 1.400,00, dentro do seu orçamento de R$ 2.000,00.";

        Resultado resultado = validador.validar(resposta, CATALOGO, Set.of(new BigDecimal("2000.00")));

        assertTrue(resultado.aprovada(), () -> "deveria aprovar: " + resultado.motivo());
    }

    @Test
    @DisplayName("Soma dos preços dos produtos citados é aceita")
    void aceitaSomaDosProdutosCitados() {
        Resultado resultado = validador.validar(
                "O Pedal Boss DS-1 Distortion [INST-0003] e a Guitarra Fender Player Stratocaster [INST-0001] "
                        + "saem por R$ 2.100,00 juntos.", CATALOGO, SEM_ORCAMENTO);

        assertTrue(resultado.aprovada(), () -> "700 + 1.400 = 2.100: " + resultado.motivo());
    }

    @Test
    @DisplayName("Produto esgotado citado como disponível ganha o aviso de esgotado")
    void avisaQueOProdutoEstaEsgotado() {
        String resposta = "A Guitarra Fender Telecaster [INST-0006] custa R$ 1.680,00 e é excelente.";

        Resultado resultado = validador.validar(resposta, CATALOGO, SEM_ORCAMENTO);

        assertTrue(resultado.aprovada());
        assertTrue(resultado.texto().startsWith(resposta), "a resposta original é mantida");
        assertTrue(resultado.texto().contains("esgotado no momento"),
                () -> "a disponibilidade vem do banco, não da IA: " + resultado.texto());
    }
}
