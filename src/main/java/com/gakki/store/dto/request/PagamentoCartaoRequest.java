package com.gakki.store.dto.request;

import com.gakki.store.domain.vendas.Parcelamento;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

import java.math.BigDecimal;

// Uma linha de pagamento em cartão (RF0036, RN0034).

public record PagamentoCartaoRequest(

        @NotNull(message = "Informe o cartão")
        Long cartaoCreditoId,

        @NotNull(message = "Informe o valor")
        @DecimalMin(value = "0.01", message = "O valor deve ser maior que zero")
        BigDecimal valor,

        // Opcional: quem não informa paga à vista. A parcela mínima depende do
        // valor da linha e é conferida no PedidoService (Parcelamento).
        @Min(value = 1, message = "O número de parcelas deve ser de 1 a 10")
        @Max(value = Parcelamento.MAXIMO_DE_PARCELAS, message = "O número de parcelas deve ser de 1 a 10")
        Integer parcelas) {

    public int quantidadeDeParcelas() {
        return parcelas == null ? 1 : parcelas;
    }
}
