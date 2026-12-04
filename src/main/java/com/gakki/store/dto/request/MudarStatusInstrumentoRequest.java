package com.gakki.store.dto.request;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

// RN0015 e RN0017 — toda inativação e toda ativação manual levam uma
// categoria e uma justificativa. A categoria é conferida pelo service
// contra a lista do sentido da mudança (CategoriaInativacao ou
// CategoriaAtivacao).
public record MudarStatusInstrumentoRequest(

        @NotBlank(message = "Selecione a categoria.")
        String categoria,

        @NotBlank(message = "Informe a justificativa.")
        @Size(min = 10, max = 255, message = "A justificativa deve ter entre 10 e 255 caracteres.")
        String justificativa) {
}
