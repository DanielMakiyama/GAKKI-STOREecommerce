package com.gakki.store.e2e.casos.catalogo;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.ApoioDoCatalogo;
import com.gakki.store.e2e.BaseCatalogoE2ETest;
import com.gakki.store.e2e.paginas.PaginaInstrumentos;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.openqa.selenium.WebElement;
import org.openqa.selenium.support.ui.ExpectedConditions;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/*
 * RF0014 — alteração do cadastro do instrumento, e RN0014 no preço.
 *
 * O pedal Ibanez TS9 (INST-0023) tem um lote de custo R$ 600,00 no grupo
 * "Padrão 40%": o piso é 600 × 1,40 = R$ 840,00, que é o preço da carga.
 * Acima do piso o administrador altera sozinho; abaixo, só com o e-mail e
 * a senha do gerente de vendas, e a autorização fica registrada.
 *
 * O @AfterEach devolve o pedal a R$ 840,00 e apaga as autorizações: o
 * preço não pode vazar para as outras suítes.
 */
@DisplayName("RF0014 — alteração de instrumento e autorização de preço (RN0014)")
class RF0014AlterarInstrumentoTest extends BaseCatalogoE2ETest {

    private static final String TUBE_SCREAMER = "INST-0023";
    private static final BigDecimal PRECO_DA_CARGA = new BigDecimal("840.00");

    @AfterEach
    void devolverPrecoDaCarga() {
        ApoioDoCatalogo.restaurarDoSeed(TUBE_SCREAMER, true, PRECO_DA_CARGA);
    }

    @Test
    @DisplayName("1. Altera os dados cadastrais pela tela (RF0014)")
    void alteraDadosCadastrais() {
        String tokenAdmin = ApiDeApoio.tokenDoAdministrador();
        String codigo = ApoioDoCatalogo.cadastrar(tokenAdmin, ApoioDoCatalogo.dadosCompletos(
                ApoioDoCatalogo.PREFIXO + "Pedal para alterar", ApoioDoCatalogo.codigoDeBarrasLivre(),
                ApoioDoCatalogo.idPorNome("fabricante", "Boss"),
                ApoioDoCatalogo.idPorNome("grupo_precificacao", "Padrão 40%"),
                ApoioDoCatalogo.idPorNome("categoria", "Pedais")));
        String nomeNovo = ApoioDoCatalogo.PREFIXO + "Pedal alterado pela tela";

        abrirAbaInstrumentos();
        filtrarPorCodigo(codigo);
        clicar(PaginaInstrumentos.botaoAlterar(codigo));
        esperarPor(PaginaInstrumentos.FORMULARIO);
        substituir(PaginaInstrumentos.NOME, nomeNovo);
        substituir(PaginaInstrumentos.ANO, "2022");
        marcarCaixa(PaginaInstrumentos.categoria("Acessórios"), true);
        clicar(PaginaInstrumentos.BOTAO_SALVAR);

        esperarTextoConter(PaginaInstrumentos.MENSAGEM, codigo + " alterado");
        var gravado = ApoioDoCatalogo.instrumento(tokenAdmin, codigo);
        assertEquals(nomeNovo, gravado.get("nome").asText());
        assertEquals(2022, gravado.get("anoFabricacao").asInt());
        assertEquals(2, gravado.get("categorias").size(), "Pedais e Acessórios (RN0012)");
    }

    @Test
    @DisplayName("2. Preço acima do mínimo da margem é alterado sem autorização (RN0014)")
    void acimaDoMinimoSemAutorizacao() {
        abrirEdicaoDoTubeScreamer();
        assertEquals("840", numeroSemZeros(atributoDe(PaginaInstrumentos.VALOR_MINIMO, "data-valor")),
                "piso = maior custo 600 + 40%");

        substituir(PaginaInstrumentos.VALOR_VENDA, "900.00");
        assertTrue(navegador.findElements(PaginaInstrumentos.BLOCO_GERENTE).isEmpty(),
                "acima do piso a tela não pede o gerente");
        clicar(PaginaInstrumentos.BOTAO_SALVAR);

        esperarTextoConter(PaginaInstrumentos.MENSAGEM, TUBE_SCREAMER + " alterado");
        assertValor("900.00", ApoioDoCatalogo.valorDeVenda(TUBE_SCREAMER), "preço gravado");
        assertEquals(0, ApoioDoCatalogo.autorizacoesDoGerente(TUBE_SCREAMER, GERENTE_EMAIL),
                "nenhuma autorização foi necessária");
    }

    @Test
    @DisplayName("3. Abaixo do mínimo sem o gerente, ou com senha errada, é recusado (RN0014)")
    void abaixoDoMinimoSemGerente() {
        abrirEdicaoDoTubeScreamer();
        substituir(PaginaInstrumentos.VALOR_VENDA, "800.00");
        esperarPor(PaginaInstrumentos.BLOCO_GERENTE);

        clicar(PaginaInstrumentos.BOTAO_SALVAR);
        esperarTextoConter(PaginaInstrumentos.ERRO_FORMULARIO, "autorização de um gerente de vendas");
        assertValor("840.00", ApoioDoCatalogo.valorDeVenda(TUBE_SCREAMER), "preço intacto");

        // O administrador tentando autorizar a si mesmo também não passa.
        preencher(PaginaInstrumentos.GERENTE_EMAIL, "admin@gakkistore.com");
        preencher(PaginaInstrumentos.GERENTE_SENHA, "Admin@2026");
        WebElement erroAnterior = esperarPor(PaginaInstrumentos.ERRO_FORMULARIO);
        clicar(PaginaInstrumentos.BOTAO_SALVAR);
        espera.until(ExpectedConditions.stalenessOf(erroAnterior));
        esperarTextoConter(PaginaInstrumentos.ERRO_FORMULARIO, "Autorização recusada");

        substituir(PaginaInstrumentos.GERENTE_EMAIL, GERENTE_EMAIL);
        substituir(PaginaInstrumentos.GERENTE_SENHA, "SenhaErrada@1");
        erroAnterior = esperarPor(PaginaInstrumentos.ERRO_FORMULARIO);
        clicar(PaginaInstrumentos.BOTAO_SALVAR);
        espera.until(ExpectedConditions.stalenessOf(erroAnterior));
        esperarTextoConter(PaginaInstrumentos.ERRO_FORMULARIO, "Autorização recusada");

        assertValor("840.00", ApoioDoCatalogo.valorDeVenda(TUBE_SCREAMER), "preço continua intacto");
        assertEquals(0, ApoioDoCatalogo.autorizacoesDoGerente(TUBE_SCREAMER, GERENTE_EMAIL));
    }

    @Test
    @DisplayName("4. Abaixo do mínimo com e-mail e senha do gerente é aceito e registrado (RN0014)")
    void abaixoDoMinimoComGerente() {
        abrirEdicaoDoTubeScreamer();
        substituir(PaginaInstrumentos.VALOR_VENDA, "800.00");
        esperarPor(PaginaInstrumentos.BLOCO_GERENTE);
        preencher(PaginaInstrumentos.GERENTE_EMAIL, GERENTE_EMAIL);
        preencher(PaginaInstrumentos.GERENTE_SENHA, GERENTE_SENHA);
        clicar(PaginaInstrumentos.BOTAO_SALVAR);

        esperarTextoConter(PaginaInstrumentos.MENSAGEM, TUBE_SCREAMER + " alterado");
        assertValor("800.00", ApoioDoCatalogo.valorDeVenda(TUBE_SCREAMER), "preço abaixo da margem gravado");
        assertEquals(1, ApoioDoCatalogo.autorizacoesDoGerente(TUBE_SCREAMER, GERENTE_EMAIL),
                "a autorização do gerente fica registrada");
    }

    // ------------------------------------------------------------

    private void abrirEdicaoDoTubeScreamer() {
        abrirAbaInstrumentos();
        filtrarPorCodigo(TUBE_SCREAMER);
        clicar(PaginaInstrumentos.botaoAlterar(TUBE_SCREAMER));
        esperarPor(PaginaInstrumentos.FORMULARIO);
        esperarCampoPreenchido(PaginaInstrumentos.VALOR_VENDA);
    }

    private static String numeroSemZeros(String valor) {
        return new BigDecimal(valor).stripTrailingZeros().toPlainString();
    }
}
