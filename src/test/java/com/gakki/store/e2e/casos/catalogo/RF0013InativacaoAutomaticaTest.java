package com.gakki.store.e2e.casos.catalogo;

import com.gakki.store.e2e.ApiDeApoio;
import com.gakki.store.e2e.ApoioDoCatalogo;
import com.gakki.store.e2e.BaseCatalogoE2ETest;
import com.gakki.store.e2e.paginas.PaginaInstrumentos;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;

import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

/*
 * RF0013 — "inativar livros sem estoque e que não possuem venda com valor
 * inferior a parâmetro predefinido no sistema". Parâmetro da demonstração:
 * R$ 100,00, com 30 dias de carência desde o cadastro.
 *
 * RN0016 — toda inativação automática é categorizada como FORA DE MERCADO.
 *
 * A rotina roda todo dia às 3h; o caso usa o botão do painel, que chama
 * exatamente o mesmo método do agendamento.
 *
 * INST-0035 (afinador antigo) é o candidato da carga: sem estoque, sem
 * venda, R$ 45,00 e cadastrado em 2025. INST-0006 (Telecaster) também
 * está sem estoque, mas tem vendas e custa mais que o parâmetro: não pode
 * ser tocado.
 */
@DisplayName("RF0013 — inativação automática de instrumentos (RN0016)")
class RF0013InativacaoAutomaticaTest extends BaseCatalogoE2ETest {

    private static final String AFINADOR_ANTIGO = "INST-0035";
    private static final String TELECASTER_ESGOTADA = "INST-0006";

    @AfterEach
    void voltarAoEstadoDaCarga() {
        ApoioDoCatalogo.restaurarDoSeed(AFINADOR_ANTIGO, true, new BigDecimal("45.00"));
    }

    @Test
    @DisplayName("1. Inativa o candidato como FORA DE MERCADO e poupa quem tem venda (RF0013, RN0016)")
    void inativaComoForaDeMercado() {
        assertTrue(ApoioDoCatalogo.ativo(AFINADOR_ANTIGO), "pré-condição: o afinador está ativo");
        boolean telecasterAtivaAntes = ApoioDoCatalogo.ativo(TELECASTER_ESGOTADA);

        abrirAbaInstrumentos();
        clicar(PaginaInstrumentos.BOTAO_INATIVACAO_AUTOMATICA);

        esperarPor(PaginaInstrumentos.RESULTADO_AUTOMATICA);
        esperarPor(PaginaInstrumentos.inativadoAutomaticamente(AFINADOR_ANTIGO));
        assertTrue(navegador.findElements(PaginaInstrumentos.inativadoAutomaticamente(TELECASTER_ESGOTADA)).isEmpty(),
                "a Telecaster está sem estoque, mas tem vendas: não entra");

        assertFalse(ApoioDoCatalogo.ativo(AFINADOR_ANTIGO), "afinador inativado no banco");
        assertEquals(telecasterAtivaAntes, ApoioDoCatalogo.ativo(TELECASTER_ESGOTADA), "Telecaster intacta");

        ApoioDoCatalogo.Historico ultimo = ApoioDoCatalogo.historico(AFINADOR_ANTIGO).get(0);
        assertEquals("INATIVACAO", ultimo.tipo());
        assertEquals("FORA_DE_MERCADO", ultimo.categoria(), "RN0016");
        assertTrue(ultimo.automatica(), "marcada como automática");
        assertTrue(ultimo.justificativa().contains("R$ 45,00"), ultimo.justificativa());

        // Na consulta, o afinador agora aparece como inativo.
        filtrarPorCodigo(AFINADOR_ANTIGO);
        esperarAtributo(PaginaInstrumentos.linha(AFINADOR_ANTIGO), "data-status", "inativo");
    }

    @Test
    @DisplayName("2. Recém-cadastrado é poupado pela carência e inativado depois dela (RF0013)")
    void carenciaDoRecemCadastrado() {
        String tokenAdmin = ApiDeApoio.tokenDoAdministrador();
        // Sem estoque, sem venda e com valor zero: atende a tudo, menos à carência.
        String novo = ApoioDoCatalogo.cadastrar(tokenAdmin, ApoioDoCatalogo.dadosCompletos(
                ApoioDoCatalogo.PREFIXO + "Afinador recém-cadastrado", ApoioDoCatalogo.codigoDeBarrasLivre(),
                ApoioDoCatalogo.idPorNome("fabricante", "Snark"),
                ApoioDoCatalogo.idPorNome("grupo_precificacao", "Padrão 40%"),
                ApoioDoCatalogo.idPorNome("categoria", "Acessórios")));

        assertEquals(200, ApoioDoCatalogo.statusAoExecutarInativacaoAutomatica(tokenAdmin));
        assertTrue(ApoioDoCatalogo.ativo(novo), "cadastrado hoje: dentro da carência de 30 dias");

        ApoioDoCatalogo.cadastradoHaDias(novo, 40);

        abrirAbaInstrumentos();
        clicar(PaginaInstrumentos.BOTAO_INATIVACAO_AUTOMATICA);
        esperarPor(PaginaInstrumentos.inativadoAutomaticamente(novo));
        assertFalse(ApoioDoCatalogo.ativo(novo), "passada a carência, é inativado");
    }

    @Test
    @DisplayName("3. Só o administrador dispara a rotina")
    void soAdministrador() {
        assertEquals(403, ApoioDoCatalogo.statusAoExecutarInativacaoAutomatica(
                ApiDeApoio.tokenDoClienteDeDemonstracao()));
    }
}
