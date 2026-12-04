package com.gakki.store.e2e.casos.catalogo;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.BaseCatalogoE2ETest;
import com.gakki.store.e2e.paginas.PaginaInstrumentos;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.openqa.selenium.WebElement;

import java.util.Set;
import java.util.stream.Collectors;

import static org.junit.jupiter.api.Assertions.assertEquals;

/*
 * RF0015 — "todos os campos utilizados para identificação do livro podem
 * ser utilizados como filtro, tanto de forma combinada como de forma
 * isolada". Na consulta administrativa entram também os inativos, que a
 * vitrine não mostra.
 *
 * Os casos afirmam QUEM aparece, pelos códigos da carga, e não quantos:
 * outras suítes criam instrumentos de teste (e os apagam no fim).
 */
@DisplayName("RF0015 — consulta de instrumentos por filtros")
class RF0015ConsultaInstrumentosTest extends BaseCatalogoE2ETest {

    @Test
    @DisplayName("1. Campos isolados: código, nome e código de barras")
    void filtrosIsolados() {
        abrirAbaInstrumentos();

        filtrarPorCodigo("INST-0003");

        limpar();
        substituir(PaginaInstrumentos.FILTRO_CODIGO_BARRAS, "7890000000021");
        clicar(PaginaInstrumentos.BOTAO_FILTRAR);
        esperarQuantidade(PaginaInstrumentos.LINHAS, 1);
        esperarPor(PaginaInstrumentos.linha("INST-0021"));

        limpar();
        substituir(PaginaInstrumentos.FILTRO_NOME, "stratocaster");
        clicar(PaginaInstrumentos.BOTAO_FILTRAR);
        esperarQuantidade(PaginaInstrumentos.LINHAS, 2);
        assertEquals(Set.of("INST-0001", "INST-0007"), codigosNaTela(), "Player e Squier Affinity");
    }

    @Test
    @DisplayName("2. Campos combinados: fabricante, categoria e status — inclusive inativos")
    void filtrosCombinados() {
        abrirAbaInstrumentos();

        // Boss + Pedais: os três pedais à venda e o DS-2 inativado na carga.
        limpar();
        selecionarPorTexto(PaginaInstrumentos.FILTRO_FABRICANTE, "Boss");
        selecionarPorTexto(PaginaInstrumentos.FILTRO_CATEGORIA, "Pedais");
        clicar(PaginaInstrumentos.BOTAO_FILTRAR);
        esperarQuantidade(PaginaInstrumentos.LINHAS, 4);
        assertEquals(Set.of("INST-0003", "INST-0022", "INST-0024", "INST-0036"), codigosNaTela());

        // + somente inativos: sobra o DS-2.
        selecionarPorTexto(PaginaInstrumentos.FILTRO_STATUS, "Somente inativos");
        clicar(PaginaInstrumentos.BOTAO_FILTRAR);
        esperarQuantidade(PaginaInstrumentos.LINHAS, 1);
        assertEquals("inativo", atributoDe(PaginaInstrumentos.linha("INST-0036"), "data-status"));
    }

    @Test
    @DisplayName("3. Só o administrador consulta o catálogo completo")
    void soAdministrador() {
        assertEquals(403, ApiDeApoio.statusDeConsulta("/instrumentos/administracao",
                ApiDeApoio.tokenDoClienteDeDemonstracao()));
        assertEquals(200, ApiDeApoio.statusDeConsulta("/instrumentos/administracao",
                ApiDeApoio.tokenDoAdministrador()));
    }

    private void limpar() {
        clicar(PaginaInstrumentos.BOTAO_LIMPAR);
        espera.until(nav -> nav.findElement(PaginaInstrumentos.FILTRO_CODIGO).getDomProperty("value").isEmpty());
    }

    private Set<String> codigosNaTela() {
        return navegador.findElements(PaginaInstrumentos.LINHAS).stream()
                .map((WebElement linha) -> linha.getDomAttribute("data-codigo"))
                .collect(Collectors.toSet());
    }
}
