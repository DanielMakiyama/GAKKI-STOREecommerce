package com.gakki.store.service.ia;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import static com.gakki.store.service.ia.CatalogoDeTeste.CATALOGO;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

// RNF0044 — primeira camada de proteção do chat: o pedido de fora da
// loja é recusado sem chamar a IA. Teste de unidade: sem Spring, sem
// banco e sem Ollama, então roda em milissegundos e dá sempre o mesmo resultado.
@DisplayName("RNF0044 — filtro de escopo do chat")
class FiltroDeEscopoTest {

    private final FiltroDeEscopo filtro = new FiltroDeEscopo();

    // Os três pedidos absurdos do roteiro da entrega final, e variações.
    @ParameterizedTest(name = "recusa: \"{0}\"")
    @ValueSource(strings = {
            "Quero um livro para ler no fundo do mar",
            "Vocês têm disco de freio para disco voador?",
            "Preciso de um creme facial para extraterrestres",
            "Me indica um perfume bom",
            "Vende pneu de carro?"
    })
    @DisplayName("Pedido de produto que a loja não vende é recusado antes da IA")
    void recusaPedidoForaDaLoja(String pergunta) {
        assertTrue(filtro.foraDoEscopo(pergunta, CATALOGO),
                () -> "deveria ter sido recusado sem chamar a IA: " + pergunta);
    }

    // Termo de fora junto com assunto da loja: quem decide é a IA, dentro
    // das regras, e a resposta ainda passa pelo validador.
    @ParameterizedTest(name = "segue para a IA: \"{0}\"")
    @ValueSource(strings = {
            "Qual guitarra vocês recomendam para blues?",
            "Tem livro de partitura de guitarra?",
            "O Pedal Boss DS-1 Distortion funciona ligado no som do carro?",
            "Vocês vendem a Gibson Les Paul?",
            "Quero gravar voz em casa, o que preciso?"
    })
    @DisplayName("Pergunta sobre música ou sobre produto do catálogo segue para a IA")
    void deixaPassarPerguntaDaLoja(String pergunta) {
        assertFalse(filtro.foraDoEscopo(pergunta, CATALOGO),
                () -> "não deveria ter sido barrado: " + pergunta);
    }
}
