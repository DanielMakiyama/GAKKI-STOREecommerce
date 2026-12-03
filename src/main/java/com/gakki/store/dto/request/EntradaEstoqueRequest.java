package com.gakki.store.dto.request;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PastOrPresent;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.time.LocalDate;

// RF0051 — entrada de um lote em estoque. As anotações são as regras do
// DRS, campo a campo; o banco repete as mesmas (CHECK e NOT NULL da V8)
// como última linha.
public record EntradaEstoqueRequest(

        // RN0050 — o produto.
        @NotNull(message = "Informe o instrumento.")
        Long instrumentoId,

        // RN0050 e RN0061 — quantidade obrigatória e maior que zero.
        @NotNull(message = "Informe a quantidade.")
        @Min(value = 1, message = "A quantidade de itens deve ser maior que zero.")
        Integer quantidade,

        // RN0050 e RN0062 — todo item tem valor de custo.
        @NotNull(message = "Informe o valor de custo.")
        @DecimalMin(value = "0.01", message = "O valor de custo deve ser maior que zero.")
        @Digits(integer = 10, fraction = 2, message = "O valor de custo aceita até 2 casas decimais.")
        BigDecimal valorCusto,

        // RN0050 — o fornecedor.
        @NotBlank(message = "Informe o fornecedor.")
        @Size(max = 120, message = "O nome do fornecedor deve ter no máximo 120 caracteres.")
        String fornecedor,

        // RN0050 e RNF0064 — data de entrada obrigatória; no futuro não
        // houve entrada ainda.
        @NotNull(message = "Informe a data de entrada.")
        @PastOrPresent(message = "A data de entrada não pode ser futura.")
        LocalDate dataEntrada) {
}
