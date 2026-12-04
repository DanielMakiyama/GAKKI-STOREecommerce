package com.gakki.store.e2e;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;

import java.math.BigDecimal;
import java.net.URI;
import java.net.URLEncoder;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.Duration;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Atalhos de preparo e conferência das suítes do catálogo (RF0011 a
 * RF0016) e do ranking de clientes (RN0027), pela API e pelo banco.
 *
 * <p>Arquivo próprio, e não mais métodos em ApiDeApoio e BancoDeApoio:
 * as duas classes já são grandes, e mexer nelas com o IntelliJ aberto
 * já fez uma edição se perder.
 *
 * <p>Todo instrumento criado pelas suítes tem nome começando com
 * {@link #PREFIXO}, para a limpeza achar só o que é de teste.
 */
public final class ApoioDoCatalogo {

    public static final String PREFIXO = "E2E ";

    private static final String URL_API = System.getProperty("e2e.api", "http://localhost:8080/api/v1");
    private static final String URL_BANCO = System.getProperty("e2e.db.url", "jdbc:postgresql://localhost:5432/gakki");
    private static final String USUARIO_BANCO = System.getProperty("e2e.db.usuario", "gakki");
    private static final String SENHA_BANCO = System.getProperty("e2e.db.senha", "gakki");

    private static final HttpClient CLIENTE = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(10))
            .build();
    private static final ObjectMapper JSON = new ObjectMapper();

    private ApoioDoCatalogo() {
    }

    // ------------------------------------------------------------
    // API
    // ------------------------------------------------------------

    /** O instrumento como o painel administrativo o vê, ativo ou não. */
    public static JsonNode instrumento(String tokenAdmin, String codigo) {
        JsonNode pagina = enviar(autenticada("/instrumentos/administracao?codigo=" + codificar(codigo), tokenAdmin)
                .GET().build()).corpo();
        if (pagina.get("content").isEmpty()) {
            throw new IllegalStateException("Nenhum instrumento com o código " + codigo);
        }
        return pagina.get("content").get(0);
    }

    /** Instrumentos (de teste ou não) cujo nome contém o trecho. */
    public static List<JsonNode> instrumentosComNome(String tokenAdmin, String trecho) {
        JsonNode pagina = enviar(autenticada("/instrumentos/administracao?size=100&nome=" + codificar(trecho), tokenAdmin)
                .GET().build()).corpo();
        List<JsonNode> lista = new ArrayList<>();
        pagina.get("content").forEach(lista::add);
        return lista;
    }

    /** Cadastra pela API e devolve o código gerado (INST-0000). */
    public static String cadastrar(String tokenAdmin, Map<String, Object> corpo) {
        Resposta resposta = postar("/instrumentos", tokenAdmin, corpo, "POST");
        if (resposta.status() != 201) {
            throw new IllegalStateException("Cadastro recusado (" + resposta.status() + "): " + resposta.texto());
        }
        return resposta.corpo().get("codigo").asText();
    }

    public static int statusAoCadastrar(String token, Map<String, Object> corpo) {
        return postar("/instrumentos", token, corpo, "POST").status();
    }

    public static int statusAoInativarSemMotivo(String token, long id) {
        Map<String, Object> corpo = new HashMap<>();
        corpo.put("categoria", "OUTRO");
        corpo.put("justificativa", "");
        return postar("/instrumentos/" + id + "/inativar", token, corpo, "PATCH").status();
    }

    public static int statusAoExecutarInativacaoAutomatica(String token) {
        return postar("/instrumentos/inativacao-automatica", token, Map.of(), "POST").status();
    }

    /** Status HTTP da página pública do produto: 200 na vitrine, 404 fora dela. */
    public static int statusNaVitrine(long instrumentoId) {
        return enviar(HttpRequest.newBuilder(URI.create(URL_API + "/instrumentos/" + instrumentoId))
                .timeout(Duration.ofSeconds(15)).GET().build()).status();
    }

    /** Corpo de cadastro completo (RN0011), com o nome e o código de barras pedidos. */
    public static Map<String, Object> dadosCompletos(String nome, String codigoBarras, long fabricanteId,
                                                     long grupoId, long categoriaId) {
        Map<String, Object> corpo = new HashMap<>();
        corpo.put("nome", nome);
        corpo.put("descricao", "Instrumento criado pela suíte de testes do catálogo.");
        corpo.put("fabricanteId", fabricanteId);
        corpo.put("grupoPrecificacaoId", grupoId);
        corpo.put("categoriaIds", List.of(categoriaId));
        corpo.put("anoFabricacao", 2024);
        corpo.put("codigoBarras", codigoBarras);
        corpo.put("pesoKg", new BigDecimal("0.40"));
        corpo.put("alturaCm", new BigDecimal("5.9"));
        corpo.put("larguraCm", new BigDecimal("12.9"));
        corpo.put("profundidadeCm", new BigDecimal("7.3"));
        return corpo;
    }

    // ------------------------------------------------------------
    // Banco — leitura
    // ------------------------------------------------------------

    public static long idPorNome(String tabela, String nome) {
        // Tabela escolhida por quem chama, dentro deste pacote de testes.
        return umLong("SELECT id FROM " + tabela + " WHERE nome = ?", nome);
    }

    /** Código de barras ainda não usado, com o prefixo 789999 dos testes. */
    public static String codigoDeBarrasLivre() {
        long maior = umLong("""
                SELECT COALESCE(MAX(CAST(codigo_barras AS BIGINT)), 7899990000000)
                FROM instrumento WHERE codigo_barras LIKE '789999%'""");
        return String.valueOf(maior + 1);
    }

    public record Historico(String tipo, String categoria, String justificativa, boolean automatica) {
    }

    /** Histórico de status do instrumento, do mais recente para o mais antigo. */
    public static List<Historico> historico(String codigo) {
        String sql = """
                SELECT h.tipo, h.categoria, h.justificativa, h.automatica
                FROM historico_status_instrumento h JOIN instrumento i ON i.id = h.instrumento_id
                WHERE i.codigo = ? ORDER BY h.criado_em DESC, h.id DESC""";
        List<Historico> itens = new ArrayList<>();
        try (Connection conexao = conectar(); PreparedStatement comando = conexao.prepareStatement(sql)) {
            comando.setString(1, codigo);
            try (ResultSet r = comando.executeQuery()) {
                while (r.next()) {
                    itens.add(new Historico(r.getString(1), r.getString(2), r.getString(3), r.getBoolean(4)));
                }
            }
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao ler o histórico de " + codigo, e);
        }
        return itens;
    }

    public static boolean ativo(String codigo) {
        return umLong("SELECT CASE WHEN ativo THEN 1 ELSE 0 END FROM instrumento WHERE codigo = ?", codigo) == 1;
    }

    public static BigDecimal valorDeVenda(String codigo) {
        try (Connection conexao = conectar();
             PreparedStatement comando = conexao.prepareStatement("SELECT valor_venda FROM instrumento WHERE codigo = ?")) {
            comando.setString(1, codigo);
            try (ResultSet r = comando.executeQuery()) {
                r.next();
                return r.getBigDecimal(1);
            }
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao ler o valor de " + codigo, e);
        }
    }

    /** RN0014 — autorizações de preço registradas para o instrumento, por um gerente. */
    public static long autorizacoesDoGerente(String codigo, String gerenteEmail) {
        return umLong("""
                SELECT count(*) FROM autorizacao_preco a JOIN instrumento i ON i.id = a.instrumento_id
                WHERE i.codigo = ? AND a.gerente_email = ?""", codigo, gerenteEmail);
    }

    /**
     * RN0027 — posição esperada do cliente, calculada direto no banco com o
     * mesmo critério da API. Nula se o cliente não tem compra efetivada.
     * Calculada na hora porque as suítes de vendas criam pedidos e mudam
     * o total do cliente de demonstração a cada execução.
     */
    public static Long posicaoNoRanking(String codigoCliente) {
        String sql = """
                SELECT r.posicao FROM (
                    SELECT p.cliente_id,
                           RANK() OVER (ORDER BY SUM(p.valor_total) DESC, COUNT(*) DESC) AS posicao
                    FROM pedido p
                    WHERE p.status IN ('APROVADA', 'EM_TRANSPORTE', 'ENTREGUE')
                    GROUP BY p.cliente_id) r
                JOIN cliente c ON c.id = r.cliente_id
                WHERE c.codigo = ?""";
        try (Connection conexao = conectar(); PreparedStatement comando = conexao.prepareStatement(sql)) {
            comando.setString(1, codigoCliente);
            try (ResultSet r = comando.executeQuery()) {
                return r.next() ? r.getLong(1) : null;
            }
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao calcular o ranking de " + codigoCliente, e);
        }
    }

    /** Código do cliente na posição 1 do ranking. */
    public static String primeiroDoRanking() {
        String sql = """
                SELECT c.codigo FROM pedido p JOIN cliente c ON c.id = p.cliente_id
                WHERE p.status IN ('APROVADA', 'EM_TRANSPORTE', 'ENTREGUE')
                GROUP BY c.codigo ORDER BY SUM(p.valor_total) DESC, COUNT(*) DESC LIMIT 1""";
        try (Connection conexao = conectar(); PreparedStatement comando = conexao.prepareStatement(sql);
             ResultSet r = comando.executeQuery()) {
            return r.next() ? r.getString(1) : null;
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao ler o primeiro do ranking", e);
        }
    }

    // ------------------------------------------------------------
    // Banco — preparo e limpeza
    // ------------------------------------------------------------

    /** RF0013 — finge que o instrumento foi cadastrado há tantos dias (passa da carência). */
    public static void cadastradoHaDias(String codigo, int dias) {
        executar("UPDATE instrumento SET criado_em = now() - make_interval(days => ?) WHERE codigo = ?", dias, codigo);
    }

    /**
     * Devolve um instrumento do seed ao estado original: ativo ou não,
     * com o preço dado, e sem o histórico e as autorizações criados
     * depois da carga (a carga só grava histórico com data de 2025).
     */
    public static void restaurarDoSeed(String codigo, boolean ativo, BigDecimal valorVenda) {
        executar("""
                DELETE FROM historico_status_instrumento
                WHERE instrumento_id = (SELECT id FROM instrumento WHERE codigo = ?)
                  AND criado_em >= TIMESTAMPTZ '2026-01-01 00:00:00-03'""", codigo);
        executar("DELETE FROM autorizacao_preco WHERE instrumento_id = (SELECT id FROM instrumento WHERE codigo = ?)",
                codigo);
        executar("UPDATE instrumento SET ativo = ?, valor_venda = ? WHERE codigo = ?", ativo, valorVenda, codigo);
    }

    /** Apaga os instrumentos criados pelas suítes (nome com o prefixo E2E). */
    public static void apagarInstrumentosDeTeste() {
        String deTeste = "(SELECT id FROM instrumento WHERE nome LIKE '" + PREFIXO + "%')";
        executar("DELETE FROM historico_status_instrumento WHERE instrumento_id IN " + deTeste);
        executar("DELETE FROM autorizacao_preco WHERE instrumento_id IN " + deTeste);
        executar("DELETE FROM item_estoque WHERE instrumento_id IN " + deTeste);
        executar("DELETE FROM instrumento_categoria WHERE instrumento_id IN " + deTeste);
        executar("DELETE FROM instrumento WHERE nome LIKE '" + PREFIXO + "%'");
    }

    // ------------------------------------------------------------
    // Infraestrutura
    // ------------------------------------------------------------

    private record Resposta(int status, String texto) {
        JsonNode corpo() {
            try {
                return JSON.readTree(texto);
            } catch (Exception e) {
                throw new IllegalStateException("Resposta não é JSON: " + texto, e);
            }
        }
    }

    private static Resposta postar(String caminho, String token, Map<String, Object> corpo, String metodo) {
        try {
            HttpRequest requisicao = autenticada(caminho, token)
                    .method(metodo, HttpRequest.BodyPublishers.ofString(JSON.writeValueAsString(corpo)))
                    .header("Content-Type", "application/json")
                    .build();
            return enviar(requisicao);
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao chamar " + caminho, e);
        }
    }

    private static HttpRequest.Builder autenticada(String caminho, String token) {
        return HttpRequest.newBuilder(URI.create(URL_API + caminho))
                .timeout(Duration.ofSeconds(15))
                .header("Authorization", "Bearer " + token);
    }

    private static Resposta enviar(HttpRequest requisicao) {
        try {
            HttpResponse<String> resposta = CLIENTE.send(requisicao, HttpResponse.BodyHandlers.ofString());
            return new Resposta(resposta.statusCode(), resposta.body());
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao chamar " + requisicao.uri(), e);
        }
    }

    private static String codificar(String valor) {
        return URLEncoder.encode(valor, StandardCharsets.UTF_8);
    }

    private static long umLong(String sql, Object... parametros) {
        try (Connection conexao = conectar(); PreparedStatement comando = conexao.prepareStatement(sql)) {
            preencher(comando, parametros);
            try (ResultSet r = comando.executeQuery()) {
                if (!r.next()) {
                    throw new IllegalStateException("Consulta sem resultado: " + sql);
                }
                return r.getLong(1);
            }
        } catch (Exception e) {
            throw new IllegalStateException("Falha na consulta: " + sql, e);
        }
    }

    private static void executar(String sql, Object... parametros) {
        try (Connection conexao = conectar(); PreparedStatement comando = conexao.prepareStatement(sql)) {
            preencher(comando, parametros);
            comando.executeUpdate();
        } catch (Exception e) {
            throw new IllegalStateException("Falha ao executar: " + sql, e);
        }
    }

    private static void preencher(PreparedStatement comando, Object... parametros) throws Exception {
        for (int i = 0; i < parametros.length; i++) {
            comando.setObject(i + 1, parametros[i]);
        }
    }

    private static Connection conectar() throws Exception {
        return DriverManager.getConnection(URL_BANCO, USUARIO_BANCO, SENHA_BANCO);
    }
}
