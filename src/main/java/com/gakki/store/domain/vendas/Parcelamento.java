package com.gakki.store.domain.vendas;

import com.gakki.store.exception.RegraDeNegocioException;

import java.math.BigDecimal;
import java.util.Locale;

// Parcelamento no cartão de crédito: sempre sem juros, em até 10 parcelas,
// e cada parcela com ao menos R$ 10,00.
//
// A regra vale para cada linha de cartão da compra, isoladamente: com dois
// cartões, cada um tem as suas parcelas. Fica numa classe própria, e não
// dentro do PedidoService, para ser testada sem banco nem Spring.

public final class Parcelamento {

    public static final int MAXIMO_DE_PARCELAS = 10;
    public static final BigDecimal PARCELA_MINIMA = new BigDecimal("10.00");

    private Parcelamento() {
    }

    public static void validar(BigDecimal valorDaLinha, int parcelas) {
        if (parcelas < 1 || parcelas > MAXIMO_DE_PARCELAS) {
            throw new RegraDeNegocioException(
                    "O número de parcelas deve ser de 1 a %d.".formatted(MAXIMO_DE_PARCELAS));
        }

        // À vista não passa por aqui: o valor mínimo da linha é da RN0034, com
        // a exceção da RN0035 (cartão abaixo de R$ 10,00 quando há cupom),
        // e continua sendo conferido pelo PedidoService.
        if (parcelas > 1 && valorDaLinha.compareTo(PARCELA_MINIMA.multiply(BigDecimal.valueOf(parcelas))) < 0) {
            throw new RegraDeNegocioException(
                    String.format(Locale.of("pt", "BR"),
                            "Em %dx, cada parcela precisa ter ao menos R$ 10,00 (esta linha de cartão tem R$ %.2f).",
                            parcelas, valorDaLinha));
        }
    }
}
