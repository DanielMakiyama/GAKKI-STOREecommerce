package com.gakki.store.e2e;

import com.gakki.store.e2e.paginas.PaginaInstrumentos;
import com.gakki.store.e2e.paginas.PaginaLogin;
import org.junit.jupiter.api.AfterEach;
import org.openqa.selenium.By;
import org.openqa.selenium.StaleElementReferenceException;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.Select;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;

/**
 * Base das suítes do catálogo (RF0011 a RF0016) e do ranking (RN0027).
 *
 * <p>Não herda de BaseVendasE2ETest: aqui não há carrinho nem pedido
 * para limpar antes de cada caso. O que estas suítes sujam — instrumento
 * de teste, histórico e preço — cada classe desfaz no próprio
 * {@code @AfterEach}, e este aqui apaga os instrumentos "E2E".
 */
public abstract class BaseCatalogoE2ETest extends BaseE2ETest {

    protected static final String GERENTE_EMAIL = "gerente@gakkistore.com";
    protected static final String GERENTE_SENHA = "Gerente@2026";

    @AfterEach
    void apagarInstrumentosDeTeste() {
        ApoioDoCatalogo.apagarInstrumentosDeTeste();
    }

    protected void entrarComoAdministradorEm(By aba) {
        abrir(PaginaLogin.CAMINHO);
        clicar(PaginaLogin.CARTAO_ADMIN);
        esperarUrlConter("/admin");
        clicar(aba);
    }

    protected void abrirAbaInstrumentos() {
        entrarComoAdministradorEm(PaginaInstrumentos.ABA);
        esperarPor(PaginaInstrumentos.PAINEL);
    }

    /** RF0015 — filtra pelo código e espera a linha do instrumento. */
    protected WebElement filtrarPorCodigo(String codigo) {
        substituir(PaginaInstrumentos.FILTRO_CODIGO, codigo);
        clicar(PaginaInstrumentos.BOTAO_FILTRAR);
        esperarQuantidade(PaginaInstrumentos.LINHAS, 1);
        return esperarPor(PaginaInstrumentos.linha(codigo));
    }

    protected void selecionarPorTexto(By seletor, String texto) {
        new Select(esperarPor(seletor)).selectByVisibleText(texto);
    }

    /** Espera um data-* assumir o valor, tolerando a lista recarregada no meio. */
    protected void esperarAtributo(By seletor, String atributo, String valor) {
        espera.until(nav -> {
            try {
                return valor.equals(nav.findElement(seletor).getDomAttribute(atributo));
            } catch (StaleElementReferenceException | org.openqa.selenium.NoSuchElementException e) {
                return false;
            }
        });
    }

    protected void esperarTextoConter(By seletor, String trecho) {
        espera.until(ExpectedConditions.textToBePresentInElementLocated(seletor, trecho));
    }

    protected static void assertValor(String esperado, BigDecimal atual, String oQue) {
        assertEquals(0, new BigDecimal(esperado).compareTo(atual),
                () -> oQue + " — esperado R$ " + esperado + ", veio R$ " + atual);
    }
}
