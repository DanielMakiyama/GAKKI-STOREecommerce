package com.gakki.store.e2e.casos.catalogo;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.ApoioDoCatalogo;
import com.gakki.store.e2e.BaseCatalogoE2ETest;
import com.gakki.store.e2e.paginas.PaginaInstrumentos;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/*
 * RF0012 e RF0016 — inativar e ativar instrumento, sempre com categoria e
 * justificativa (RN0015 e RN0017), que ficam no histórico.
 *
 * Usa dois instrumentos da carga:
 *   INST-0034 (capotraste) — ativo e à venda, para ser inativado;
 *   INST-0036 (pedal DS-2) — inativado na carga como "Descontinuado",
 *                            para ser ativado.
 * O @AfterEach devolve os dois ao estado da carga.
 */
@DisplayName("RF0012/RF0016 — inativação e ativação de instrumento (RN0015, RN0017)")
class RF0012InativarAtivarInstrumentoTest extends BaseCatalogoE2ETest {

    private static final String CAPOTRASTE = "INST-0034";
    private static final String PEDAL_DESCONTINUADO = "INST-0036";

    @AfterEach
    void voltarAoEstadoDaCarga() {
        ApoioDoCatalogo.restaurarDoSeed(CAPOTRASTE, true, new BigDecimal("98.00"));
        ApoioDoCatalogo.restaurarDoSeed(PEDAL_DESCONTINUADO, false, new BigDecimal("770.00"));
    }

    @Test
    @DisplayName("1. Inativar com categoria e justificativa tira da vitrine e grava o histórico (RF0012, RN0015)")
    void inativaComMotivo() {
        long id = ApoioDoCatalogo.instrumento(ApiDeApoio.tokenDoAdministrador(), CAPOTRASTE).get("id").asLong();
        assertEquals(200, ApoioDoCatalogo.statusNaVitrine(id), "antes, à venda na loja");

        abrirAbaInstrumentos();
        filtrarPorCodigo(CAPOTRASTE);
        clicar(PaginaInstrumentos.botaoStatus(CAPOTRASTE));
        esperarAtributo(PaginaInstrumentos.FORM_STATUS, "data-acao", "inativar");
        esperarOpcoesCarregadas();
        selecionarPorValor(PaginaInstrumentos.STATUS_CATEGORIA, "DESCONTINUADO");
        preencher(PaginaInstrumentos.STATUS_JUSTIFICATIVA, "Fabricante encerrou a linha deste modelo.");
        clicar(PaginaInstrumentos.BOTAO_CONFIRMAR_STATUS);

        esperarTextoConter(PaginaInstrumentos.MENSAGEM, CAPOTRASTE + " inativado");
        esperarAtributo(PaginaInstrumentos.linha(CAPOTRASTE), "data-status", "inativo");
        assertFalse(ApoioDoCatalogo.ativo(CAPOTRASTE), "inativado no banco");
        assertEquals(404, ApoioDoCatalogo.statusNaVitrine(id), "inativo sai da loja");

        ApoioDoCatalogo.Historico ultimo = ApoioDoCatalogo.historico(CAPOTRASTE).get(0);
        assertEquals("INATIVACAO", ultimo.tipo());
        assertEquals("DESCONTINUADO", ultimo.categoria());
        assertEquals("Fabricante encerrou a linha deste modelo.", ultimo.justificativa());
        assertFalse(ultimo.automatica());

        // O histórico também aparece na tela.
        clicar(PaginaInstrumentos.botaoHistorico(CAPOTRASTE));
        esperarPor(PaginaInstrumentos.HISTORICO);
        assertEquals("DESCONTINUADO", atributoDe(PaginaInstrumentos.ITENS_HISTORICO, "data-categoria"));
    }

    @Test
    @DisplayName("2. Sem categoria ou sem justificativa a inativação é recusada (RN0015)")
    void inativacaoSemMotivoRecusada() {
        abrirAbaInstrumentos();
        filtrarPorCodigo(CAPOTRASTE);
        clicar(PaginaInstrumentos.botaoStatus(CAPOTRASTE));
        esperarPor(PaginaInstrumentos.FORM_STATUS);
        esperarOpcoesCarregadas();

        // Sem categoria.
        preencher(PaginaInstrumentos.STATUS_JUSTIFICATIVA, "Justificativa sem categoria escolhida.");
        clicar(PaginaInstrumentos.BOTAO_CONFIRMAR_STATUS);
        esperarTextoConter(PaginaInstrumentos.ERRO_STATUS, "Selecione a categoria");

        // Justificativa curta demais.
        selecionarPorValor(PaginaInstrumentos.STATUS_CATEGORIA, "OUTRO");
        substituir(PaginaInstrumentos.STATUS_JUSTIFICATIVA, "curta");
        clicar(PaginaInstrumentos.BOTAO_CONFIRMAR_STATUS);
        esperarTextoConter(PaginaInstrumentos.ERRO_STATUS, "entre 10 e 255 caracteres");

        assertTrue(ApoioDoCatalogo.ativo(CAPOTRASTE), "continua ativo");
        assertTrue(ApoioDoCatalogo.historico(CAPOTRASTE).isEmpty(), "nada no histórico");

        // Pela API, sem a tela, a regra é a mesma.
        long id = ApoioDoCatalogo.instrumento(ApiDeApoio.tokenDoAdministrador(), CAPOTRASTE).get("id").asLong();
        assertEquals(400, ApoioDoCatalogo.statusAoInativarSemMotivo(ApiDeApoio.tokenDoAdministrador(), id));
    }

    @Test
    @DisplayName("3. Ativar com categoria e justificativa volta para a vitrine e grava o histórico (RF0016, RN0017)")
    void ativaComMotivo() {
        long id = ApoioDoCatalogo.instrumento(ApiDeApoio.tokenDoAdministrador(), PEDAL_DESCONTINUADO)
                .get("id").asLong();
        assertEquals(404, ApoioDoCatalogo.statusNaVitrine(id), "inativo na carga, fora da loja");

        abrirAbaInstrumentos();
        filtrarPorCodigo(PEDAL_DESCONTINUADO);
        assertEquals("inativo", atributoDe(PaginaInstrumentos.linha(PEDAL_DESCONTINUADO), "data-status"));
        clicar(PaginaInstrumentos.botaoStatus(PEDAL_DESCONTINUADO));
        esperarAtributo(PaginaInstrumentos.FORM_STATUS, "data-acao", "ativar");
        esperarOpcoesCarregadas();
        selecionarPorValor(PaginaInstrumentos.STATUS_CATEGORIA, "RETORNO_AO_MERCADO");
        preencher(PaginaInstrumentos.STATUS_JUSTIFICATIVA, "Fornecedor voltou a importar o modelo.");
        clicar(PaginaInstrumentos.BOTAO_CONFIRMAR_STATUS);

        esperarTextoConter(PaginaInstrumentos.MENSAGEM, PEDAL_DESCONTINUADO + " ativado");
        esperarAtributo(PaginaInstrumentos.linha(PEDAL_DESCONTINUADO), "data-status", "ativo");
        assertEquals(200, ApoioDoCatalogo.statusNaVitrine(id), "ativo e com preço, volta para a loja");

        List<ApoioDoCatalogo.Historico> historico = ApoioDoCatalogo.historico(PEDAL_DESCONTINUADO);
        assertEquals("ATIVACAO", historico.get(0).tipo());
        assertEquals("RETORNO_AO_MERCADO", historico.get(0).categoria());
        assertEquals("INATIVACAO", historico.get(1).tipo(), "a inativação da carga continua no histórico");
    }

    // A lista de categorias vem da API depois que o formulário abre.
    private void esperarOpcoesCarregadas() {
        espera.until(nav -> nav.findElements(org.openqa.selenium.By.cssSelector(
                "[data-testid='status-categoria'] option")).size() > 1);
    }
}
