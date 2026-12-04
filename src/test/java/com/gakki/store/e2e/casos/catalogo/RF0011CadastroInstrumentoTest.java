package com.gakki.store.e2e.casos.catalogo;

import com.fasterxml.jackson.databind.JsonNode;
import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.ApoioDoCatalogo;
import com.gakki.store.e2e.BaseCatalogoE2ETest;
import com.gakki.store.e2e.paginas.PaginaInstrumentos;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

/*
 * RF0011 — cadastro de instrumento, com os dados obrigatórios da RN0011
 * adaptados do livro: nome, descrição, fabricante, categorias, ano,
 * código de barras (EAN-13), dimensões e grupo de precificação.
 *
 * O instrumento nasce ativo, sem estoque e com valor zero: o preço vem da
 * margem do grupo sobre o custo (RN0013), e o custo só existe na primeira
 * entrada em estoque. Por isso ele ainda não aparece na vitrine.
 */
@DisplayName("RF0011 — cadastro de instrumento (RN0011)")
class RF0011CadastroInstrumentoTest extends BaseCatalogoE2ETest {

    private static final Pattern CODIGO = Pattern.compile("INST-\\d{4,}");

    private String tokenAdmin;

    @BeforeEach
    void entrarNaApi() {
        tokenAdmin = ApiDeApoio.tokenDoAdministrador();
    }

    @Test
    @DisplayName("1. Cadastro completo pela tela: ativo, sem estoque, valor zero e fora da vitrine (RF0011)")
    void cadastroCompletoPelaTela() {
        String nome = ApoioDoCatalogo.PREFIXO + "Pedal Boss SD-1 Super OverDrive";
        String codigoBarras = ApoioDoCatalogo.codigoDeBarrasLivre();

        abrirAbaInstrumentos();
        clicar(PaginaInstrumentos.BOTAO_NOVO);
        preencherFormulario(nome, codigoBarras);
        clicar(PaginaInstrumentos.BOTAO_SALVAR);

        esperarTextoConter(PaginaInstrumentos.MENSAGEM, "cadastrado");
        String codigo = codigoNaMensagem();

        JsonNode instrumento = ApoioDoCatalogo.instrumento(tokenAdmin, codigo);
        assertEquals(nome, instrumento.get("nome").asText());
        assertEquals("Boss", instrumento.get("fabricante").asText());
        assertEquals(codigoBarras, instrumento.get("codigoBarras").asText());
        assertEquals(List.of("Pedais"), List.of(instrumento.get("categorias").get(0).asText()));
        assertEquals(2023, instrumento.get("anoFabricacao").asInt());
        assertValor("0.40", new BigDecimal(instrumento.get("pesoKg").asText()), "peso");
        assertValor("5.9", new BigDecimal(instrumento.get("alturaCm").asText()), "altura");
        assertTrue(instrumento.get("ativo").asBoolean(), "nasce ativo");
        assertEquals(0, instrumento.get("quantidadeEstoque").asInt(), "nasce sem estoque");
        assertValor("0", new BigDecimal(instrumento.get("valorVenda").asText()),
                "sem custo ainda, o valor é zero até a primeira entrada (RN0013)");

        assertEquals(404, ApoioDoCatalogo.statusNaVitrine(instrumento.get("id").asLong()),
                "sem preço, o instrumento não aparece na loja");

        // E aparece para o administrador na consulta (RF0015).
        filtrarPorCodigo(codigo);
        assertEquals("ativo", atributoDe(PaginaInstrumentos.linha(codigo), "data-status"));
    }

    @Test
    @DisplayName("2. Sem os dados obrigatórios o cadastro é recusado e nada é gravado (RN0011)")
    void dadosObrigatorios() {
        String nome = ApoioDoCatalogo.PREFIXO + "Instrumento incompleto";

        abrirAbaInstrumentos();
        clicar(PaginaInstrumentos.BOTAO_NOVO);
        preencher(PaginaInstrumentos.NOME, nome);
        clicar(PaginaInstrumentos.BOTAO_SALVAR);

        String erro = textoDe(PaginaInstrumentos.ERRO_FORMULARIO);
        assertTrue(erro.contains("Informe o código de barras"), erro);
        assertTrue(erro.contains("Informe o fabricante"), erro);
        assertTrue(erro.contains("Selecione ao menos uma categoria"), erro);
        assertTrue(erro.contains("Informe o peso"), erro);
        assertTrue(ApoioDoCatalogo.instrumentosComNome(tokenAdmin, nome).isEmpty(), "nada foi gravado");

        // As mesmas regras valem para quem chama a API sem passar pela tela.
        Map<String, Object> eanCurto = dadosValidos("EAN curto");
        eanCurto.put("codigoBarras", "789000000001");
        assertEquals(400, ApoioDoCatalogo.statusAoCadastrar(tokenAdmin, eanCurto), "EAN-13 com 12 dígitos");

        Map<String, Object> semCategoria = dadosValidos("Sem categoria");
        semCategoria.put("categoriaIds", List.of());
        assertEquals(400, ApoioDoCatalogo.statusAoCadastrar(tokenAdmin, semCategoria), "sem categoria (RN0012)");

        Map<String, Object> semGrupo = dadosValidos("Sem grupo");
        semGrupo.remove("grupoPrecificacaoId");
        assertEquals(400, ApoioDoCatalogo.statusAoCadastrar(tokenAdmin, semGrupo), "sem grupo de precificação (RN0013)");

        Map<String, Object> semDimensao = dadosValidos("Sem altura");
        semDimensao.remove("alturaCm");
        assertEquals(400, ApoioDoCatalogo.statusAoCadastrar(tokenAdmin, semDimensao), "sem altura");
    }

    @Test
    @DisplayName("3. Código de barras já usado por outro instrumento é recusado")
    void codigoDeBarrasRepetido() {
        abrirAbaInstrumentos();
        clicar(PaginaInstrumentos.BOTAO_NOVO);
        // 7890000000001 é o código de barras da guitarra INST-0001 da carga.
        preencherFormulario(ApoioDoCatalogo.PREFIXO + "Guitarra repetida", "7890000000001");
        clicar(PaginaInstrumentos.BOTAO_SALVAR);

        esperarTextoConter(PaginaInstrumentos.ERRO_FORMULARIO,
                "Já existe um instrumento com o código de barras 7890000000001");
    }

    @Test
    @DisplayName("4. Só o administrador cadastra instrumento")
    void soAdministradorCadastra() {
        String tokenCliente = ApiDeApoio.tokenDoClienteDeDemonstracao();
        assertEquals(403, ApoioDoCatalogo.statusAoCadastrar(tokenCliente, dadosValidos("Cadastro de cliente")));
    }

    // ------------------------------------------------------------

    private void preencherFormulario(String nome, String codigoBarras) {
        esperarPor(PaginaInstrumentos.FORMULARIO);
        preencher(PaginaInstrumentos.NOME, nome);
        preencher(PaginaInstrumentos.DESCRICAO, "Overdrive assimétrico, timbre quente e médio realçado.");
        selecionarPorTexto(PaginaInstrumentos.FABRICANTE, "Boss");
        selecionarPorTexto(PaginaInstrumentos.GRUPO, "Padrão 40% (40%)");
        marcarCaixa(PaginaInstrumentos.categoria("Pedais"), true);
        preencher(PaginaInstrumentos.ANO, "2023");
        preencher(PaginaInstrumentos.CODIGO_BARRAS, codigoBarras);
        preencher(PaginaInstrumentos.PESO, "0.4");
        preencher(PaginaInstrumentos.ALTURA, "5.9");
        preencher(PaginaInstrumentos.LARGURA, "12.9");
        preencher(PaginaInstrumentos.PROFUNDIDADE, "7.3");
    }

    private String codigoNaMensagem() {
        Matcher achado = CODIGO.matcher(textoDe(PaginaInstrumentos.MENSAGEM));
        assertTrue(achado.find(), "a mensagem deveria trazer o código gerado");
        return achado.group();
    }

    private Map<String, Object> dadosValidos(String sufixo) {
        return ApoioDoCatalogo.dadosCompletos(ApoioDoCatalogo.PREFIXO + sufixo,
                ApoioDoCatalogo.codigoDeBarrasLivre(),
                ApoioDoCatalogo.idPorNome("fabricante", "Boss"),
                ApoioDoCatalogo.idPorNome("grupo_precificacao", "Padrão 40%"),
                ApoioDoCatalogo.idPorNome("categoria", "Pedais"));
    }
}
