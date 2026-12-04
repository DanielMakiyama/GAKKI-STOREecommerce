package com.gakki.store.dto.request;

import jakarta.validation.Valid;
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
 * RF0014 — alteração do cadastro do instrumento.
 *
 * <p>Os mesmos dados obrigatórios do cadastro (RN0011), mais o valor de
 * venda. A RN0014 deixa o administrador mudar o preço dentro da margem
 * do grupo; abaixo dela, só com {@code autorizacaoGerente}, que é
 * opcional e só é exigida nesse caso.
 */
public record AlterarInstrumentoRequest(

        @NotBlank(message = "Informe o nome do instrumento.")
        @Size(max = 150, message = "O nome deve ter no máximo 150 caracteres.")
        String nome,

        @NotBlank(message = "Informe a descrição do instrumento.")
        @Size(max = 500, message = "A descrição deve ter no máximo 500 caracteres.")
        String descricao,

        @NotNull(message = "Informe o fabricante.")
        Long fabricanteId,

        @NotNull(message = "Informe o grupo de precificação.")
        Long grupoPrecificacaoId,

        @NotEmpty(message = "Selecione ao menos uma categoria.")
        List<@NotNull Long> categoriaIds,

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
        BigDecimal profundidadeCm,

        // RN0014 — o preço pedido. Zero só é válido enquanto o instrumento
        // não tem custo (nenhuma entrada em estoque ainda).
        @NotNull(message = "Informe o valor de venda.")
        @DecimalMin(value = "0.00", message = "O valor de venda não pode ser negativo.")
        @Digits(integer = 10, fraction = 2, message = "O valor de venda aceita até 2 casas decimais.")
        BigDecimal valorVenda,

        @Valid
        AutorizacaoGerenteRequest autorizacaoGerente) {
}
