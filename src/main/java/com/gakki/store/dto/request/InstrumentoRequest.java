package com.gakki.store.dto.request;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

import java.math.BigDecimal;
import java.util.List;

/**
 * RF0011 — cadastro de instrumento.
 *
 * <p>Cada anotação é um item da RN0011 adaptada ao instrumento: nome
 * (título), descrição (sinopse), fabricante (autor/editora), categorias,
 * ano, código de barras (ISBN), dimensões e grupo de precificação.
 *
 * <p>Não há valor de venda aqui de propósito: a RN0013 diz que o preço
 * vem da margem do grupo sobre o custo, e o custo só existe depois da
 * primeira entrada em estoque (RF0051, RF0052).
 */
public record InstrumentoRequest(

        @NotBlank(message = "Informe o nome do instrumento.")
        @Size(max = 150, message = "O nome deve ter no máximo 150 caracteres.")
        String nome,

        @NotBlank(message = "Informe a descrição do instrumento.")
        @Size(max = 500, message = "A descrição deve ter no máximo 500 caracteres.")
        String descricao,

        @NotNull(message = "Informe o fabricante.")
        Long fabricanteId,

        // RN0013 — todo instrumento pertence a um grupo de precificação.
        @NotNull(message = "Informe o grupo de precificação.")
        Long grupoPrecificacaoId,

        // RN0012 — uma ou mais categorias.
        @NotEmpty(message = "Selecione ao menos uma categoria.")
        List<@NotNull Long> categoriaIds,

        // O limite superior fino (não pode ser de um ano futuro) é do
        // service, que conhece a data de hoje.
        @NotNull(message = "Informe o ano de fabricação.")
        @Min(value = 1900, message = "O ano de fabricação deve ser a partir de 1900.")
        @Max(value = 2100, message = "Ano de fabricação inválido.")
        Short anoFabricacao,

        @NotBlank(message = "Informe o código de barras.")
        @Pattern(regexp = "^\\d{13}$", message = "O código de barras deve ter 13 dígitos (EAN-13).")
        String codigoBarras,

        @NotNull(message = "Informe o peso.")
        @DecimalMin(value = "0.01", message = "O peso deve ser maior que zero.")
        @Digits(integer = 4, fraction = 2, message = "O peso aceita até 2 casas decimais.")
        BigDecimal pesoKg,

        @NotNull(message = "Informe a altura.")
        @DecimalMin(value = "0.1", message = "A altura deve ser maior que zero.")
        @Digits(integer = 5, fraction = 1, message = "A altura aceita 1 casa decimal.")
        BigDecimal alturaCm,

        @NotNull(message = "Informe a largura.")
        @DecimalMin(value = "0.1", message = "A largura deve ser maior que zero.")
        @Digits(integer = 5, fraction = 1, message = "A largura aceita 1 casa decimal.")
        BigDecimal larguraCm,

        @NotNull(message = "Informe a profundidade.")
        @DecimalMin(value = "0.1", message = "A profundidade deve ser maior que zero.")
        @Digits(integer = 5, fraction = 1, message = "A profundidade aceita 1 casa decimal.")
        BigDecimal profundidadeCm) {
}
