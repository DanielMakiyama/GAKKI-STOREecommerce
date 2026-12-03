package com.gakki.store.e2e.casos.vendas;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.BancoDeApoio;
import com.gakki.store.e2e.BaseVendasE2ETest;
import com.gakki.store.e2e.paginas.PaginaEstoque;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.openqa.selenium.JavascriptExecutor;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.HashMap;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;

/*
 * Controle de estoque — entrada de lotes (RF0051) e valor de venda
 * (RF0052, RN0051), com as validações da entrada (RN0050, RN0061, RN0062,
 * RNF0064).
 *
 * O pedal do seed tem um lote de custo R$ 500,00 e o grupo "Padrão 40%",
 * por isso vende a R$ 700,00. As contas dos casos partem daí.
 *
 * Cada caso usa um fornecedor próprio de teste, e o @AfterEach apaga os
 * lotes dele e devolve preço e estoque do pedal: as suítes de vendas
 * contam com R$ 700,00 e 8 unidades.
 */
@DisplayName("RF0051 — entrada em estoque e valor de venda")
class RF0051EntradaEstoqueTest extends BaseVendasE2ETest {

    private static final String FORNECEDOR = "E2E Fornecedor de Teste";
    private static final ZoneId FUSO_DA_LOJA = ZoneId.of("America/Sao_Paulo");

    private BigDecimal precoOriginal;

    @BeforeEach
    void guardarPrecoDoPedal() {
        precoOriginal = ApiDeApoio.precoDoInstrumento(PEDAL);
    }

    @AfterEach
    void desfazerEntradas() {
        BancoDeApoio.desfazerEntradasDeTeste(FORNECEDOR, PEDAL, precoOriginal);
        BancoDeApoio.restaurarEstoqueDoSeed();
    }

    @Test
    @DisplayName("1. Entrada pela tela soma ao estoque e recalcula o valor de venda (RF0051, RF0052)")
    void entradaSomaAoEstoqueERecalculaOPreco() {
        int estoqueAntes = ApiDeApoio.estoqueDoInstrumento(PEDAL);
        int lotesAntes = BancoDeApoio.quantidadeDeLotes(PEDAL);

        entrarComoAdministradorEm(PaginaEstoque.ABA);
        registrarPelaTela(PEDAL, 3, "550.00", hoje());

        // R$ 550,00 é o maior custo agora: 550 × 1,40 = R$ 770,00.
        WebElement resultado = esperarPor(PaginaEstoque.RESULTADO);
        assertEquals(String.valueOf(estoqueAntes + 3), resultado.getDomAttribute("data-quantidade-estoque"),
                "o estoque deveria somar as 3 unidades do lote");
        assertValor("770.00", new BigDecimal(resultado.getDomAttribute("data-valor-venda")),
                "valor de venda = maior custo (550) + 40% do grupo");

        // Gravado, não só exibido: o catálogo já vende pelo preço novo.
        assertEquals(estoqueAntes + 3, ApiDeApoio.estoqueDoInstrumento(PEDAL), "estoque no catálogo");
        assertValor("770.00", ApiDeApoio.precoDoInstrumento(PEDAL), "preço no catálogo");
        assertEquals(lotesAntes + 1, BancoDeApoio.quantidadeDeLotes(PEDAL), "um lote novo registrado");
    }

    @Test
    @DisplayName("2. Lote mais barato não baixa o preço: vale o maior custo registrado (RN0051)")
    void loteMaisBaratoNaoBaixaOPreco() {
        int estoqueAntes = ApiDeApoio.estoqueDoInstrumento(PEDAL);

        entrarComoAdministradorEm(PaginaEstoque.ABA);
        registrarPelaTela(PEDAL, 2, "600.00", hoje());
        assertValor("840.00", valorDeVendaNoResultado(), "600 × 1,40 — o lote mais caro define o preço");

        // O cartão do resultado é recriado a cada entrada: espera o novo.
        WebElement anterior = esperarPor(PaginaEstoque.RESULTADO);
        registrarPelaTela(PEDAL, 5, "450.00", hoje());
        espera.until(ExpectedConditions.stalenessOf(anterior));
        assertValor("840.00", valorDeVendaNoResultado(),
                "custo menor (450) não baixa o preço: todos os itens valem o mesmo, pelo maior custo");

        assertEquals(estoqueAntes + 2 + 5, ApiDeApoio.estoqueDoInstrumento(PEDAL), "os dois lotes entram no estoque");
        assertValor("840.00", ApiDeApoio.precoDoInstrumento(PEDAL), "preço no catálogo");
    }

    @Test
    @DisplayName("3. Entrada sem os dados obrigatórios é recusada (RN0050, RN0061, RN0062, RNF0064)")
    void entradaSemDadosObrigatoriosERecusada() {
        String tokenAdmin = ApiDeApoio.tokenDoAdministrador();
        long pedal = ApiDeApoio.idDoInstrumento(PEDAL);
        int estoqueAntes = ApiDeApoio.estoqueDoInstrumento(PEDAL);
        int lotesAntes = BancoDeApoio.quantidadeDeLotes(PEDAL);

        // A regra é do backend: vale para quem chamar a API sem passar pela tela.
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(pedal, 0, "550.00", FORNECEDOR, hoje())),
                "RN0061 — quantidade zero");
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(pedal, 3, "0.00", FORNECEDOR, hoje())),
                "RN0062 — custo zero");
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(pedal, 3, null, FORNECEDOR, hoje())),
                "RN0062 — sem custo");
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(pedal, 3, "550.00", "   ", hoje())),
                "RN0050 — sem fornecedor");
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(pedal, 3, "550.00", FORNECEDOR, null)),
                "RNF0064 — sem data de entrada");
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin,
                        entrada(pedal, 3, "550.00", FORNECEDOR, hoje().plusDays(1))),
                "data de entrada no futuro");
        assertEquals(400, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(null, 3, "550.00", FORNECEDOR, hoje())),
                "RN0050 — sem instrumento");
        assertEquals(404, ApiDeApoio.statusAoRegistrarEntrada(tokenAdmin, entrada(999_999L, 3, "550.00", FORNECEDOR, hoje())),
                "instrumento inexistente");
        assertEquals(403, ApiDeApoio.statusAoRegistrarEntrada(token, entrada(pedal, 3, "550.00", FORNECEDOR, hoje())),
                "cliente não registra entrada de estoque");

        // Nenhuma tentativa recusada mudou nada.
        assertEquals(estoqueAntes, ApiDeApoio.estoqueDoInstrumento(PEDAL), "estoque intacto");
        assertEquals(lotesAntes, BancoDeApoio.quantidadeDeLotes(PEDAL), "nenhum lote gravado");
        assertValor(precoOriginal.toPlainString(), ApiDeApoio.precoDoInstrumento(PEDAL), "preço intacto");
    }

    // ------------------------------------------------------------
    // Passos e leitura
    // ------------------------------------------------------------

    private void registrarPelaTela(String codigo, int quantidade, String custo, LocalDate data) {
        esperarPor(PaginaEstoque.opcaoDoInstrumento(codigo)).click();
        substituir(PaginaEstoque.QUANTIDADE, String.valueOf(quantidade));
        substituir(PaginaEstoque.CUSTO, custo);
        substituir(PaginaEstoque.FORNECEDOR, FORNECEDOR);
        preencherData(PaginaEstoque.DATA, data);
        clicar(PaginaEstoque.BOTAO_REGISTRAR);
    }

    // Campo de data controlado pelo React: o valor entra pelo setter nativo
    // e o evento input avisa o React, como na suíte da análise.
    private void preencherData(org.openqa.selenium.By campo, LocalDate data) {
        WebElement elemento = esperarPor(campo);
        ((JavascriptExecutor) navegador).executeScript("""
                const campo = arguments[0];
                const definirValor = Object.getOwnPropertyDescriptor(HTMLInputElement.prototype, 'value').set;
                definirValor.call(campo, arguments[1]);
                campo.dispatchEvent(new Event('input', { bubbles: true }));
                """, elemento, data.toString());
    }

    private BigDecimal valorDeVendaNoResultado() {
        return new BigDecimal(esperarPor(PaginaEstoque.RESULTADO).getDomAttribute("data-valor-venda"));
    }

    private static Map<String, Object> entrada(Long instrumentoId, int quantidade, String custo,
                                               String fornecedor, LocalDate data) {
        // HashMap e não Map.of: o caso precisa mandar campo nulo.
        Map<String, Object> corpo = new HashMap<>();
        corpo.put("instrumentoId", instrumentoId);
        corpo.put("quantidade", quantidade);
        corpo.put("valorCusto", custo == null ? null : new BigDecimal(custo));
        corpo.put("fornecedor", fornecedor);
        corpo.put("dataEntrada", data == null ? null : data.toString());
        return corpo;
    }

    private static LocalDate hoje() {
        return LocalDate.now(FUSO_DA_LOJA);
    }
}
