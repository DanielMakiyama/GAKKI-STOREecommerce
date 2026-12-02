package com.gakki.store.service.ia;

import com.gakki.store.domain.vendas.Instrumento;
import org.springframework.stereotype.Component;

import java.text.Normalizer;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.stream.Collectors;

/*
 * RNF0044 — primeira camada de proteção do chat: pedidos fora do que a
 * loja vende são recusados ANTES de chegar à IA.
 *
 * O roteiro da entrega final cita pedidos como "livro para ler no fundo
 * do mar", "disco de freio para disco voador" e "creme facial para
 * extraterrestres". Um modelo pequeno (3B) tende a "ajudar" mesmo assim
 * e inventar um produto; uma lista de termos é determinística, não custa
 * a chamada à IA e dá a mesma resposta toda vez.
 *
 * A recusa só acontece quando a pergunta tem termo de fora da loja E
 * nenhum termo de música nem produto do catálogo: "livro de partitura"
 * ou "cabo para a guitarra do meu carro" seguem para a IA, que responde
 * dentro das regras (segunda camada) e passa pelo ValidadorDeRespostaIa
 * (terceira camada).
 */
@Component
public class FiltroDeEscopo {

    public static final String RECUSA =
            "Desculpe, a GAKKI STORE vende apenas instrumentos musicais e acessórios, então não "
                    + "temos esse produto e não consigo ajudar com esse pedido. Se quiser, posso indicar algo "
                    + "do nosso catálogo, como guitarras, teclados, pedais ou interfaces de áudio.";

    // Sem acento e em minúsculas: a pergunta é normalizada do mesmo jeito.
    private static final Set<String> TERMOS_FORA_DA_LOJA = Set.of(
            "livro", "livros", "revista", "revistas", "freio", "freios", "pneu", "pneus",
            "carro", "carros", "moto", "motos", "creme", "cremes", "maquiagem", "batom",
            "shampoo", "perfume", "perfumes", "remedio", "remedios", "medicamento", "medicamentos",
            "comida", "pizza", "lanche", "roupa", "roupas", "geladeira", "fogao", "sofa",
            "extraterrestre", "extraterrestres", "alienigena", "alienigenas", "racao");

    private static final Set<String> EXPRESSOES_FORA_DA_LOJA = Set.of("disco voador", "fundo do mar");

    private static final Set<String> TERMOS_DA_LOJA = Set.of(
            "instrumento", "instrumentos", "musica", "musical", "musicais", "musico", "banda",
            "guitarra", "guitarras", "violao", "violoes", "baixo", "contrabaixo", "teclado", "teclados",
            "piano", "sintetizador", "bateria", "pedal", "pedais", "corda", "cordas", "amplificador",
            "amplificadores", "microfone", "microfones", "interface", "audio", "partitura", "partituras",
            "palheta", "palhetas", "afinador", "ukulele", "violino", "saxofone", "flauta",
            "tocar", "gravar", "gravacao", "estudio");

    public boolean foraDoEscopo(String pergunta, List<Instrumento> catalogo) {
        String texto = normalizar(pergunta);
        Set<String> palavras = Arrays.stream(texto.split("[^a-z0-9]+"))
                .filter(palavra -> !palavra.isBlank())
                .collect(Collectors.toSet());

        boolean pedeAlgoDeFora = palavras.stream().anyMatch(TERMOS_FORA_DA_LOJA::contains)
                || EXPRESSOES_FORA_DA_LOJA.stream().anyMatch(texto::contains);
        if (!pedeAlgoDeFora) {
            return false;
        }

        boolean falaDaLoja = palavras.stream().anyMatch(TERMOS_DA_LOJA::contains)
                || catalogo.stream().anyMatch(produto -> citaProduto(texto, produto));
        return !falaDaLoja;
    }

    private static boolean citaProduto(String texto, Instrumento produto) {
        return texto.contains(normalizar(produto.getCodigo())) || texto.contains(normalizar(produto.getNome()));
    }

    static String normalizar(String texto) {
        if (texto == null) {
            return "";
        }
        return Normalizer.normalize(texto, Normalizer.Form.NFD)
                .replaceAll("\\p{M}", "")
                .toLowerCase(Locale.ROOT);
    }
}
