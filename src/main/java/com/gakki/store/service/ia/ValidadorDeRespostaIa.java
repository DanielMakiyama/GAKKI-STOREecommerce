package com.gakki.store.service.ia;

import com.gakki.store.domain.vendas.Instrumento;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Collectors;

/*
 * RNF0044 — terceira camada de proteção do chat: a resposta da IA é
 * conferida contra o catálogo do banco ANTES de ser gravada e mostrada.
 *
 * A primeira camada (FiltroDeEscopo) barra o pedido absurdo; a segunda
 * são as regras do prompt (ContextoRecomendacaoService). Nenhuma das duas
 * garante que o modelo não invente: esta classe é a garantia. Ela reprova
 * a resposta que:
 *   1. cita um código INST-0000 que não existe no catálogo;
 *   2. traz um preço que não é o de um produto citado na própria
 *      resposta (nem a soma deles, nem o orçamento do cliente);
 *   3. afirma que a loja tem o produto sem citar nenhum do catálogo
 *      ("temos sim", "está disponível").
 * Reprovada, o cliente recebe RESPOSTA_SEGURA no lugar.
 *
 * E corrige a disponibilidade: produto citado que está esgotado ganha o
 * aviso, mesmo que a IA não o tenha dado.
 *
 * Sem acesso ao banco: recebe o catálogo pronto, o que deixa a regra
 * testável sem Spring e sem Ollama.
 */
@Component
public class ValidadorDeRespostaIa {

    public static final String RESPOSTA_SEGURA =
            "Não encontrei essa informação no catálogo da GAKKI STORE, então prefiro não arriscar "
                    + "uma resposta. Posso te ajudar a escolher entre os instrumentos e acessórios que temos?";

    private static final Pattern CODIGO = Pattern.compile("\\bINST-\\d{4}\\b", Pattern.CASE_INSENSITIVE);

    // R$ 840,00 · R$ 1.400,00 · R$1400 · R$ 35
    private static final Pattern PRECO =
            Pattern.compile("R\\$\\s*(\\d{1,3}(?:\\.\\d{3})+|\\d+)(?:,(\\d{1,2}))?");

    // Só afirmações diretas: "temos sim", "temos o/a", "está disponível",
    // "em estoque". "Temos ótimas opções" não é afirmação sobre um produto.
    private static final Pattern AFIRMA_DISPONIBILIDADE = Pattern.compile(
            "\\btemos (sim|o|a|os|as|esse|essa|este|esta)\\b|\\b(esta|estao) disponive(l|is)\\b|\\bem estoque\\b");

    // Frase negativa não é afirmação: "não temos esse produto".
    private static final Pattern NEGACAO = Pattern.compile("\\b(nao|nem)\\b[^.!?]*");

    public record Resultado(String texto, boolean aprovada, String motivo) {

        static Resultado aprovada(String texto) {
            return new Resultado(texto, true, null);
        }

        static Resultado reprovada(String motivo) {
            return new Resultado(RESPOSTA_SEGURA, false, motivo);
        }
    }

    /**
     * @param valoresDoCliente valores que a resposta pode citar sem ser
     *                         preço de produto — hoje, o orçamento máximo
     *                         que o cliente declarou nas preferências
     */
    public Resultado validar(String resposta, List<Instrumento> catalogo, Set<BigDecimal> valoresDoCliente) {
        if (resposta == null || resposta.isBlank()) {
            return Resultado.reprovada("resposta vazia");
        }

        // 1. Código que não existe.
        Set<String> codigosDoCatalogo = catalogo.stream()
                .map(produto -> produto.getCodigo().toUpperCase())
                .collect(Collectors.toSet());
        Matcher codigo = CODIGO.matcher(resposta);
        while (codigo.find()) {
            if (!codigosDoCatalogo.contains(codigo.group().toUpperCase())) {
                return Resultado.reprovada("código inexistente no catálogo: " + codigo.group());
            }
        }

        String normalizada = FiltroDeEscopo.normalizar(resposta);
        List<Instrumento> citados = catalogo.stream()
                .filter(produto -> normalizada.contains(FiltroDeEscopo.normalizar(produto.getCodigo()))
                        || normalizada.contains(FiltroDeEscopo.normalizar(produto.getNome())))
                .toList();

        // 2. Preço que não é de nenhum produto citado.
        Set<BigDecimal> permitidos = valoresPermitidos(citados, valoresDoCliente);
        Matcher preco = PRECO.matcher(resposta);
        while (preco.find()) {
            BigDecimal valor = paraValor(preco);
            if (permitidos.stream().noneMatch(permitido -> permitido.compareTo(valor) == 0)) {
                return Resultado.reprovada("preço sem produto correspondente: " + preco.group());
            }
        }

        // 3. Afirma ter o produto sem citar nenhum do catálogo.
        String semNegacoes = NEGACAO.matcher(normalizada).replaceAll("");
        if (citados.isEmpty() && AFIRMA_DISPONIBILIDADE.matcher(semNegacoes).find()) {
            return Resultado.reprovada("afirma disponibilidade sem citar produto do catálogo");
        }

        return Resultado.aprovada(avisarEsgotados(resposta, normalizada, citados));
    }

    private static Set<BigDecimal> valoresPermitidos(List<Instrumento> citados, Set<BigDecimal> valoresDoCliente) {
        Set<BigDecimal> permitidos = new HashSet<>(valoresDoCliente);
        BigDecimal soma = BigDecimal.ZERO;
        for (Instrumento produto : citados) {
            permitidos.add(produto.getValorVenda());
            soma = soma.add(produto.getValorVenda());
        }
        // "Os dois saem por R$ 1.540,00" é conta sobre preços reais.
        permitidos.add(soma);
        return permitidos;
    }

    private static BigDecimal paraValor(Matcher preco) {
        String inteiros = preco.group(1).replace(".", "");
        String centavos = preco.group(2) == null ? "00" : preco.group(2);
        return new BigDecimal(inteiros + "." + centavos);
    }

    // Disponibilidade vem do banco, não do modelo.
    private static String avisarEsgotados(String resposta, String normalizada, List<Instrumento> citados) {
        List<String> avisos = new ArrayList<>();
        for (Instrumento produto : citados) {
            boolean esgotado = produto.getQuantidadeEstoque() == null || produto.getQuantidadeEstoque() <= 0;
            if (esgotado && !normalizada.contains("esgotad")) {
                avisos.add("%s [%s] está esgotado no momento.".formatted(produto.getNome(), produto.getCodigo()));
            }
        }
        return avisos.isEmpty() ? resposta : resposta + "\n\nObservação: " + String.join(" ", avisos);
    }
}
