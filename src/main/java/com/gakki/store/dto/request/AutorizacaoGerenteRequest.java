package com.gakki.store.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;

// RN0014 — credenciais do gerente de vendas que autoriza, na própria
// operação, um preço abaixo da margem do grupo. Não abre sessão: o
// backend só confere a senha e o papel, e registra quem autorizou.
public record AutorizacaoGerenteRequest(

        @NotBlank(message = "Informe o e-mail do gerente de vendas.")
        @Email(message = "E-mail do gerente inválido.")
        String email,

        @NotBlank(message = "Informe a senha do gerente de vendas.")
        String senha) {
}
