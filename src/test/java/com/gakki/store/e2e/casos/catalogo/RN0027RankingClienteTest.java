package com.gakki.store.e2e.casos.catalogo;

import com.gakki.store.e2e.ApoioDoCatalogo;
import com.gakki.store.e2e.BaseCatalogoE2ETest;
import com.gakki.store.e2e.paginas.PaginaAdmin;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.openqa.selenium.By;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotNull;

/*
 * RN0027 — "o cliente deve receber um ranking numérico com base no seu
 * perfil de compra".
 *
 * Critério: posição pelo total gasto em compras efetivadas (aprovadas, em
 * transporte ou entregues), com o número de compras como desempate. Quem
 * não tem compra efetivada não entra no ranking.
 *
 * A posição esperada é calculada no banco na hora do caso, e não fixada:
 * as suítes de vendas criam compras para o cliente de demonstração a cada
 * execução, e o ranking muda com elas — que é justamente a regra.
 */
@DisplayName("RN0027 — ranking de clientes pelo perfil de compra")
class git RN0027RankingClienteTest extends BaseCatalogoE2ETest {

    @Test
    @DisplayName("1. O primeiro do ranking aparece como 1º na consulta de clientes")
    void primeiroDoRanking() {
        String primeiro = ApoioDoCatalogo.primeiroDoRanking();
        assertNotNull(primeiro, "a carga tem compras efetivadas");

        entrarComoAdministradorEm(PaginaAdmin.ABA_CLIENTES);
        filtrarCliente(primeiro);

        assertEquals("1", atributoDe(PaginaAdmin.linhaComCodigo(primeiro), "data-ranking"));
        assertEquals("1º", textoDe(rankingDe(primeiro)));
    }

    @Test
    @DisplayName("2. A posição de cada cliente bate com o total gasto calculado no banco")
    void posicaoBateComOBanco() {
        entrarComoAdministradorEm(PaginaAdmin.ABA_CLIENTES);

        for (String codigo : new String[] {"CLI-0002", "CLI-0003", "CLI-0005"}) {
            Long esperada = ApoioDoCatalogo.posicaoNoRanking(codigo);
            filtrarCliente(codigo);
            assertEquals(esperada == null ? "" : String.valueOf(esperada),
                    atributoDe(PaginaAdmin.linhaComCodigo(codigo), "data-ranking"),
                    "posição de " + codigo);
        }
    }

    @Test
    @DisplayName("3. Cliente sem compra efetivada fica fora do ranking")
    void semCompraForaDoRanking() {
        // Beatriz (CLI-0004) está inativa desde a carga e nunca comprou.
        assertEquals(null, ApoioDoCatalogo.posicaoNoRanking("CLI-0004"), "pré-condição da carga");

        entrarComoAdministradorEm(PaginaAdmin.ABA_CLIENTES);
        filtrarCliente("CLI-0004");

        assertEquals("", atributoDe(PaginaAdmin.linhaComCodigo("CLI-0004"), "data-ranking"));
        assertEquals("—", textoDe(rankingDe("CLI-0004")));
    }

    private void filtrarCliente(String codigo) {
        esperarPor(PaginaAdmin.BUSCA);
        substituir(PaginaAdmin.FILTRO_CODIGO, codigo);
        clicar(PaginaAdmin.BOTAO_FILTRAR);
        esperarQuantidade(PaginaAdmin.LINHAS, 1);
        esperarPor(PaginaAdmin.linhaComCodigo(codigo));
    }

    private static By rankingDe(String codigo) {
        return By.cssSelector("tr[data-codigo='" + codigo + "'] [data-testid='ranking-cliente']");
    }
}
